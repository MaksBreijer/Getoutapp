import SwiftData
import SwiftUI

/// Routes between the three top-level surfaces. Priority order matters:
/// 1. Alarm takeover — any ringing or unverified alarm locks the whole UI,
///    even right after a cold launch (state restoration after force-quit).
/// 2. Onboarding — until the user has paired a tag and finished setup.
/// 3. Dashboard — everyday alarm management.
struct RootView: View {
    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query private var configs: [UserConfig]

    var body: some View {
        ZStack {
            if app.alarmService.awaitingVerification {
                AlarmTakeoverView()
                    .transition(.opacity)
            } else if configs.first?.hasCompletedOnboarding != true {
                OnboardingFlowView()
                    .transition(.opacity)
            } else {
                DashboardView()
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.4), value: app.alarmService.awaitingVerification)
        .task {
            _ = UserConfig.fetchOrCreate(in: context)
            app.bootstrap()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                app.focusShield.restoreIfNeeded()
            }
        }
    }
}
