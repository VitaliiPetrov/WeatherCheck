import Foundation
import Observation

@Observable
@MainActor
final class AddNoteViewModel {
    private let notesStore: NotesStore
    private let weatherService: WeatherServicing
    private let defaultCity = "Kyiv"

    var noteText: String = ""
    var isSaving: Bool = false
    var alertMessage: String?

    init(notesStore: NotesStore, weatherService: WeatherServicing) {
        self.notesStore = notesStore
        self.weatherService = weatherService
    }

    func save() async -> Bool {
        let trimmed = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            alertMessage = "Please enter some text for the note."
            return false
        }

        isSaving = true
        alertMessage = nil
        defer { isSaving = false }

        do {
            let weather = try await weatherService.fetchCurrentWeather(city: defaultCity)
            let note = WeatherNote(
                id: UUID(),
                text: trimmed,
                createdAt: Date(),
                locationName: weather.locationName,
                temperatureCelsius: weather.temperatureCelsius,
                conditionDescription: weather.conditionDescription,
                iconCode: weather.iconCode
            )
            try notesStore.add(note)
            noteText = ""
            return true
        } catch let e as LocalizedError {
            alertMessage = e.errorDescription ?? "Something went wrong while saving."
            return false
        } catch {
            alertMessage = "Something went wrong while saving."
            return false
        }
    }

    func clearAlert() {
        alertMessage = nil
    }
}
