import Foundation
import Observation

@Observable
@MainActor
final class NoteDetailViewModel {
    private let weatherService: WeatherServicing

    let note: WeatherNote
    var forecastItems: [ForecastListItem] = []
    var isLoadingForecast: Bool = false
    var forecastError: String?

    init(note: WeatherNote, weatherService: WeatherServicing) {
        self.note = note
        self.weatherService = weatherService
    }

    func loadForecastIfNeeded() async {
        guard forecastItems.isEmpty, !isLoadingForecast else { return }
        isLoadingForecast = true
        forecastError = nil
        defer { isLoadingForecast = false }

        let city = note.locationName.trimmingCharacters(in: .whitespacesAndNewlines)
        let queryCity = city.isEmpty ? "Kyiv" : city

        do {
            forecastItems = try await weatherService.fetchForecast(
                city: queryCity,
                referenceDate: note.createdAt,
                dayCount: 7
            )
        } catch let e as LocalizedError {
            forecastError = e.errorDescription ?? "Could not load the forecast."
        } catch {
            forecastError = "Could not load the forecast."
        }
    }
}
