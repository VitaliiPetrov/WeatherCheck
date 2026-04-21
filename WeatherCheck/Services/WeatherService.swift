import Foundation

final class WeatherService: WeatherServicing, @unchecked Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchCurrentWeather(city: String) async throws -> CurrentWeatherSummary {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw WeatherServiceError.emptyCity }

        let place = try await geocode(city: trimmed)
        let url = try Self.forecastURL(
            latitude: place.latitude,
            longitude: place.longitude,
            includeHourly: false
        )

        let (data, response) = try await dataTask(url: url)
        try validateHTTP(response: response, body: data)

        let decoded = try decoder.decode(OpenMeteoForecastResponse.self, from: data)
        let code = decoded.current.weather_code
        return CurrentWeatherSummary(
            locationName: place.displayName,
            temperatureCelsius: decoded.current.temperature_2m,
            conditionDescription: WMOWeatherStyle.description(for: code),
            iconCode: WMOWeatherStyle.iconCode(wmoCode: code)
        )
    }

    func fetchForecast(city: String, referenceDate: Date, dayCount: Int) async throws -> [ForecastListItem] {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw WeatherServiceError.emptyCity }
        let days = max(1, min(dayCount, 16))

        let place = try await geocode(city: trimmed)
        let url = try Self.forecastURL(
            latitude: place.latitude,
            longitude: place.longitude,
            includeHourly: true,
            forecastDays: max(days, 10)
        )

        let (data, response) = try await dataTask(url: url)
        try validateHTTP(response: response, body: data)

        let decoded = try decoder.decode(OpenMeteoForecastResponse.self, from: data)
        guard let hourly = decoded.hourly else { return [] }

        let forecastTZ = forecastTimeZone(from: decoded)
        let slots = parseHourlySlots(hourly: hourly, timeZone: forecastTZ)
        return pickOneSlotPerDay(
            slots: slots,
            forecastTimeZone: forecastTZ,
            referenceDate: referenceDate,
            maxDays: days
        )
    }

    private func geocode(city: String) async throws -> (latitude: Double, longitude: Double, displayName: String) {
        guard var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search") else {
            throw WeatherServiceError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json"),
        ]
        guard let url = components.url else { throw WeatherServiceError.invalidURL }

        let (data, response) = try await dataTask(url: url)
        try validateHTTP(response: response, body: data)

        let decoded = try decoder.decode(OpenMeteoGeocodeResponse.self, from: data)
        guard let first = decoded.results?.first else {
            throw WeatherServiceError.locationNotFound
        }

        let parts = [first.name, first.country].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let displayName = parts.joined(separator: ", ")
        return (first.latitude, first.longitude, displayName.isEmpty ? first.name : displayName)
    }

    private func dataTask(url: URL) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(from: url)
        } catch {
            throw WeatherServiceError.noNetwork(error)
        }
    }

    private func forecastTimeZone(from response: OpenMeteoForecastResponse) -> TimeZone {
        if let id = response.timezone?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty,
           let tz = TimeZone(identifier: id) {
            return tz
        }
        return TimeZone(secondsFromGMT: response.utcOffsetSeconds) ?? .gmt
    }

    private struct HourSlot {
        let date: Date
        let temperatureCelsius: Double
        let weatherCode: Int
        let minutesSinceMidnight: Int
    }

    private func parseHourlySlots(hourly: OpenMeteoForecastResponse.Hourly, timeZone: TimeZone) -> [HourSlot] {
        let formatter = Self.openMeteoHourlyFormatter(timeZone: timeZone)
        let formatterWithSeconds: DateFormatter = {
            let f = Self.openMeteoHourlyFormatter(timeZone: timeZone)
            f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            return f
        }()

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        var slots: [HourSlot] = []
        slots.reserveCapacity(hourly.time.count)

        for index in 0 ..< min(hourly.time.count, hourly.temperature_2m.count, hourly.weather_code.count) {
            let timeString = hourly.time[index]
            guard let date = formatter.date(from: timeString) ?? formatterWithSeconds.date(from: timeString) else {
                continue
            }
            let hour = calendar.component(.hour, from: date)
            let minute = calendar.component(.minute, from: date)
            slots.append(
                HourSlot(
                    date: date,
                    temperatureCelsius: hourly.temperature_2m[index],
                    weatherCode: hourly.weather_code[index],
                    minutesSinceMidnight: hour * 60 + minute
                )
            )
        }
        return slots
    }

    private func pickOneSlotPerDay(
        slots: [HourSlot],
        forecastTimeZone: TimeZone,
        referenceDate: Date,
        maxDays: Int
    ) -> [ForecastListItem] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = forecastTimeZone

        let refHour = calendar.component(.hour, from: referenceDate)
        let refMinute = calendar.component(.minute, from: referenceDate)
        let refMinutes = refHour * 60 + refMinute

        var byDayStart: [Date: [HourSlot]] = [:]
        for slot in slots {
            let dayStart = calendar.startOfDay(for: slot.date)
            byDayStart[dayStart, default: []].append(slot)
        }

        let sortedDayStarts = byDayStart.keys.sorted()
        var result: [ForecastListItem] = []
        result.reserveCapacity(maxDays)

        for dayStart in sortedDayStarts.prefix(maxDays) {
            guard let candidates = byDayStart[dayStart], !candidates.isEmpty else { continue }
            guard let best = candidates.min(by: { a, b in
                let da = abs(a.minutesSinceMidnight - refMinutes)
                let db = abs(b.minutesSinceMidnight - refMinutes)
                if da != db { return da < db }
                return a.date < b.date
            }) else { continue }
            result.append(
                ForecastListItem(
                    id: UUID(),
                    date: best.date,
                    temperatureCelsius: best.temperatureCelsius,
                    conditionDescription: WMOWeatherStyle.description(for: best.weatherCode),
                    iconCode: WMOWeatherStyle.iconCode(wmoCode: best.weatherCode)
                )
            )
        }
        return result
    }

    private static func openMeteoHourlyFormatter(timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return formatter
    }

    private static func forecastURL(
        latitude: Double,
        longitude: Double,
        includeHourly: Bool,
        forecastDays: Int = 10
    ) throws -> URL {
        guard var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast") else {
            throw WeatherServiceError.invalidURL
        }
        let cappedDays = min(max(forecastDays, 1), 16)
        var items: [URLQueryItem] = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,weather_code,is_day"
            ),
        ]
        if includeHourly {
            items.append(URLQueryItem(name: "hourly", value: "temperature_2m,weather_code"))
            items.append(URLQueryItem(name: "forecast_days", value: String(cappedDays)))
        }
        components.queryItems = items
        guard let url = components.url else { throw WeatherServiceError.invalidURL }
        return url
    }

    private func validateHTTP(response: URLResponse, body: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw WeatherServiceError.invalidResponse(statusCode: -1)
        }
        guard (200 ... 299).contains(http.statusCode) else {
            throw WeatherServiceError.invalidResponse(statusCode: http.statusCode)
        }
    }
}
