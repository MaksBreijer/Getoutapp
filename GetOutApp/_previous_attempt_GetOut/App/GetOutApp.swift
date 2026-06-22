//
//  GetOutApp.swift
//  GetOut
//
//  App entry point. Wires up the SwiftData container and the shared app state,
//  then hands off to the root view which decides what to show.
//

import SwiftUI
import SwiftData

@main
struct GetOutApp: App {
    /// The shared SwiftData container for the whole app.
    private let modelContainer = GetOutStore.makeContainer()

    /// App-wide observable state and services.
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(appState.alarmScheduler)
                .environment(appState.focusManager)
                .preferredColorScheme(.dark)
                .tint(Theme.sunshine)
        }
        .modelContainer(modelContainer)
    }
}
