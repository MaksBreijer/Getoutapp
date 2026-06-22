//
//  AppState.swift
//  GetOut
//
//  App-wide, observable navigation/session state. Crucially, it owns the
//  "are we mid-alarm?" decision used to force the full-screen blocking scan UI
//  on launch — the backbone of the anti-cheat restoration requirement.
//

import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class AppState {

    /// Top-level routing for the root view.
    enum Route: Equatable {
        case launching
        case onboarding
        case main
        /// A blocking, full-screen alarm is firing for this AlarmKit id.
        case alarmRinging(alarmKitID: UUID)
    }

    private(set) var route: Route = .launching

    /// Shared service objects, injected into the environment.
    let alarmScheduler: AlarmScheduler
    let focusManager: FocusBlockManager

    private var context: ModelContext?

    init(
        alarmScheduler: AlarmScheduler = AlarmScheduler(),
        focusManager: FocusBlockManager = FocusBlockManager()
    ) {
        self.alarmScheduler = alarmScheduler
        self.focusManager = focusManager
    }

    /// Called once the SwiftData context is available (from the root view).
    func bootstrap(context: ModelContext) {
        self.context = context

        // Keep the streak honest across days the app wasn't opened.
        StreakManager(context: context).reconcile()

        restoreRoute()
    }

    // MARK: - Routing

    /// Determines the launch destination. If a persisted ring state says an
    /// alarm is active, we jump straight back into the blocking scan screen —
    /// even if the app was force-quit and relaunched mid-alarm.
    func restoreRoute() {
        guard let context else { return }
        let profile = context.loadOrCreateProfile()

        if profile.hasActiveAlarm, let id = profile.ringingAlarmKitID {
            route = .alarmRinging(alarmKitID: id)
        } else if profile.onboardingCompleted {
            route = .main
        } else {
            route = .onboarding
        }
    }

    func completeOnboarding() {
        guard let context else { return }
        let profile = context.loadOrCreateProfile()
        profile.onboardingCompleted = true
        try? context.save()
        route = .main
    }

    // MARK: - Alarm lifecycle (called by the AlarmKit observation loop in Phase 2)

    /// Marks an alarm as actively ringing and pins the UI to the scan screen.
    func enterRinging(alarmKitID: UUID) {
        guard let context else { return }
        let profile = context.loadOrCreateProfile()
        profile.ringState = .ringing
        profile.ringingAlarmKitID = alarmKitID
        try? context.save()
        route = .alarmRinging(alarmKitID: alarmKitID)
    }

    /// Clears the ringing state after a verified NFC scan and returns to the app.
    func resolveRinging() {
        guard let context else { return }
        let profile = context.loadOrCreateProfile()
        profile.ringState = .idle
        profile.ringingAlarmKitID = nil
        try? context.save()
        route = .main
    }
}
