import SwiftUI

struct WeatherNotesRootView: View {
    @Environment(\.weatherService) private var weatherService

    private let notesStore: NotesStore
    @State private var listViewModel: NoteListViewModel
    @State private var isPresentingAddNote = false

    init(notesStore: NotesStore) {
        self.notesStore = notesStore
        _listViewModel = State(initialValue: NoteListViewModel(notesStore: notesStore))
    }

    var body: some View {
        NavigationStack {
            NoteListView(viewModel: listViewModel, isPresentingAddNote: $isPresentingAddNote)
                .navigationDestination(for: WeatherNote.self) { note in
                    NoteDetailView(note: note, weatherService: weatherService)
                }
        }
        .sheet(isPresented: $isPresentingAddNote, onDismiss: {
            listViewModel.refreshFromStore()
        }) {
            AddNoteView(
                viewModel: AddNoteViewModel(notesStore: notesStore, weatherService: weatherService)
            )
        }
    }
}
