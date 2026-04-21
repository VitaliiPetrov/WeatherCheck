import SwiftUI

@main
struct WeatherCheckApp: App {
    @State private var notesStore = NotesStore()
    @State private var weatherService = WeatherService()

    var body: some Scene {
        WindowGroup {
            WeatherNotesRootView(notesStore: notesStore)
                .environment(notesStore)
                .environment(\.weatherService, weatherService)
        }
    }
}
