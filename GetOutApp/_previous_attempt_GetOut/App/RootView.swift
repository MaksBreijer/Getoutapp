//
//  RootView.swift
//  GetOut
//
//  Routes between launch, onboarding, the main app, and the blocking alarm
//  screen. Restoration runs on appear so a mid-alarm relaunch lands directly on
//  the scan UI.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            AuroraBackground(animated: !isAlarmRinging)

            switch appState.route {
            case .launching:
                LaunchView()

            case .onboarding:
                OnboardingContainerView()
                    .transition(.opacity)

            case .main:
                MainPlaceholderView()
                    .transition(.opacity)

            case .alarmRinging(let alarmKitID):
                // Phase 2 replaces this with the full CoreNFC scan loop.
                AlarmRingingPlaceholderView(alarmKitID: alarmKitID)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: appState.route)
        .task {
            appState.bootstrap(context: modelContext)
        }
    }

    private var isAlarmRinging: Bool {
        if case .alarmRinging = appState.route { return true }
        return false
    }
}

// MARK: - Launch

private struct LaunchView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "sunrise.fill")
                .font(.system(size: 56))
                .accentGradientForeground()
            Text("GetOut")
                .font(.getOutDisplay(40))
                .foregroundStyle(Theme.textPrimary)
        }
    }
}

// MARK: - Phase-2 placeholders
// These compile and route correctly now; their real implementations (dashboard,
// NFC scan loop) land in Phase 2.

private struct MainPlaceholderView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 20) {
            Text("You're all set")
                .font(.getOutDisplay(30))
                .foregroundStyle(Theme.textPrimary)
            Text("The alarm dashboard, streak tracker, and settings arrive in Phase 2.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

private struct AlarmRingingPlaceholderView: View {
    let alarmKitID: UUID
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "wave.3.right.circle.fill")
                .font(.system(size: 72))
                .accentGradientForeground()
            Text("Scan to GetOut")
                .font(.getOutDisplay(34))
                .foregroundStyle(Theme.textPrimary)
            Text("The only way out is your paired NFC tag.\nFull scan loop ships in Phase 2.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}
