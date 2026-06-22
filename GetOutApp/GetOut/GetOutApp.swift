import SwiftData
import SwiftUI

@main
struct GetOutApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .preferredColorScheme(.dark)
                .tint(.sunshine)
        }
        .modelContainer(Persistence.container)
    }
}
