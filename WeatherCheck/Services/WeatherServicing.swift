import Foundation

protocol WeatherServicing: Sendable {
    func fetchCurrentWeather(city: String) async throws -> CurrentWeatherSummary
    func fetchForecast(city: String, referenceDate: Date, dayCount: Int) async throws -> [ForecastListItem]
}
