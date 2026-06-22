//
//  UserProfile.swift
//  GetOut
//
//  A singleton-style record holding onboarding state, the motivation-calculator
//  result, streak counters, and the current alarm ring state (for restoration).
//

import Foundation
import SwiftData

@Model
final class UserProfile {
    /// There is only ever one profile; this constant id makes "fetch or create"
    /// trivial and idempotent.
    @Attribute(.unique) var id: UUID

    // Onboarding -------------------------------------------------------------
    var onboardingCompleted: Bool

    /// Minutes the user said they typically waste in bed, captured by the
    /// motivation calculator. Drives the "saved hours" projections.
    var typicalSnoozeMinutes: Int

    // Streaks ----------------------------------------------------------------
    var currentStreak: Int
    var longestStreak: Int

    /// The local day (midnight) of the most recent successful, snooze-free wake.
    var lastSuccessfulWakeDay: Date?

    // Live alarm state (persisted for crash/relaunch restoration) ------------
    var ringStateRaw: String

    /// The AlarmKit id of the alarm currently ringing, if any. Lets a relaunched
    /// app jump straight back into the blocking scan screen for the right alarm.
    var ringingAlarmKitID: UUID?

    init() {
        self.id = UserProfile.singletonID
        self.onboardingCompleted = false
        self.typicalSnoozeMinutes = 15
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastSuccessfulWakeDay = nil
        self.ringStateRaw = AlarmRingState.idle.rawValue
        self.ringingAlarmKitID = nil
    }

    static let singletonID = UUID(uuidString: "00000000-0000-0000-0000-00000000DEAD")!
}

// MARK: - Derived accessors

extension UserProfile {
    var ringState: AlarmRingState {
        get { AlarmRingState(rawValue: ringStateRaw) ?? .idle }
        set { ringStateRaw = newValue.rawValue }
    }

    /// True when the app should present the full-screen blocking scan UI.
    var hasActiveAlarm: Bool {
        ringState == .ringing || ringState == .scanning
    }
}

// MARK: - Motivation math

extension UserProfile {
    /// Projected hours reclaimed per month if the user stops snoozing.
    /// Assumes one alarm per day; deliberately simple and motivating.
    var projectedSavedHoursPerMonth: Double {
        Double(typicalSnoozeMinutes) * 30.0 / 60.0
    }

    var projectedSavedHoursPerYear: Double {
        Double(typicalSnoozeMinutes) * 365.0 / 60.0
    }

    /// Full days per year — the showstopper number for the onboarding reveal.
    var projectedSavedDaysPerYear: Double {
        projectedSavedHoursPerYear / 24.0
    }
}
