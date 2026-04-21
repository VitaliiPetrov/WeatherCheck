import SwiftUI

struct NoteListView: View {
    @Environment(NotesStore.self) private var notesStore
    @Bindable var viewModel: NoteListViewModel
    @Binding var isPresentingAddNote: Bool

    var body: some View {
        Group {
            if notesStore.notes.isEmpty {
                ContentUnavailableView(
                    "No notes yet",
                    systemImage: "note.text",
                    description: Text("Tap + to add a note. Weather for Kyiv is saved automatically.\n\nWeather data: Open-Meteo.com (free, no API key).")
                )
            } else {
                List {
                    ForEach(notesStore.notes) { note in
                        NavigationLink(value: note) {
                            NoteRowView(note: note)
                        }
                    }
                    .onDelete(perform: viewModel.delete)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Weather notes")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isPresentingAddNote = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .accessibilityLabel("Add note")
            }
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { viewModel.alertMessage != nil },
            set: { if !$0 { viewModel.clearAlert() } }
        )) {
            Button("OK", role: .cancel) { viewModel.clearAlert() }
        } message: {
            Text(viewModel.alertMessage ?? "")
        }
    }
}
