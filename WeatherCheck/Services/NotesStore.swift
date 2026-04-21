import Foundation
import Observation

@Observable
@MainActor
final class NotesStore {
    private(set) var notes: [WeatherNote] = []
    private let defaults: UserDefaults
    private let storageKey = "WeatherCheck.notes.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func load() {
        guard let data = defaults.data(forKey: storageKey) else {
            notes = []
            return
        }
        do {
            notes = try JSONDecoder().decode([WeatherNote].self, from: data)
        } catch {
            notes = []
        }
    }

    func add(_ note: WeatherNote) throws {
        notes.insert(note, at: 0)
        try persist()
    }

    func delete(noteID: UUID) throws {
        notes.removeAll { $0.id == noteID }
        try persist()
    }

    func delete(at offsets: IndexSet) throws {
        notes.remove(atOffsets: offsets)
        try persist()
    }

    func note(id: UUID) -> WeatherNote? {
        notes.first { $0.id == id }
    }

    private func persist() throws {
        let data = try JSONEncoder().encode(notes)
        defaults.set(data, forKey: storageKey)
    }
}
