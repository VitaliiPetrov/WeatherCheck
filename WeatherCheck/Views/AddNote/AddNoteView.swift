import SwiftUI

struct AddNoteView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: AddNoteViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What did you do?", text: $viewModel.noteText, axis: .vertical)
                        .lineLimit(3 ... 8)
                } footer: {
                    Text("Example: jog, commute to work, walked in the park.")
                }
            }
            .navigationTitle("New note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            let ok = await viewModel.save()
                            if ok { dismiss() }
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .overlay {
                if viewModel.isSaving {
                    ZStack {
                        Color.black.opacity(0.15)
                            .ignoresSafeArea()
                        ProgressView("Fetching weather…")
                            .padding(20)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .alert("Could not save", isPresented: Binding(
                get: { viewModel.alertMessage != nil },
                set: { if !$0 { viewModel.clearAlert() } }
            )) {
                Button("OK", role: .cancel) { viewModel.clearAlert() }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }
        }
    }
}
