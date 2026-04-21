import Foundation
import Observation

@Observable
@MainActor
final class NoteListViewModel {
    private let notesStore: NotesStore
    var alertMessage: String?

    init(notesStore: NotesStore) {
        self.notesStore = notesStore
    }

    func refreshFromStore() {
        notesStore.load()
    }

    func delete(at offsets: IndexSet) {
        do {
            try notesStore.delete(at: offsets)
        } catch {
            alertMessage = "Could not delete the note. Try again."
        }
    }

    func clearAlert() {
        alertMessage = nil
    }
}
