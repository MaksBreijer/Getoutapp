//
//  AlarmModel.swift
//  GetOut
//
//  The SwiftData record describing a user-configured alarm. This is the app's
//  source of truth; each enabled record maps to one scheduled AlarmKit alarm
//  via `alarmKitID`.
//

import Foundation
import SwiftData

@Model
final class AlarmModel {
    /// Stable app-side identifier (also used as the AlarmKit alarm id).
    @Attribute(.unique) var id: UUID

    var label: String

    /// Local wake time, decomposed so it is independent of any specific date.
    var hour: Int
    var minute: Int

    /// Days the alarm repeats. An empty array means a one-time alarm.
    var repeatDays: [Weekday]

    var isEnabled: Bool

    /// Name of the bundled sound used for the AlarmKit alert.
    var soundName: String

    /// Raw value of the active ``EmergencySnoozePolicy``.
    var snoozePolicyRaw: Int

    /// Raw value of the post-alarm ``FocusBlockDuration``.
    var focusDurationRaw: Int

    /// Whether a Screen Time shield should be raised after a successful scan.
    var focusBlockEnabled: Bool

    /// The AlarmKit alarm identifier currently scheduled for this record, if any.
    /// Kept distinct from `id` so we can detect drift between our store and the
    /// system, and reconcile on launch.
    var alarmKitID: UUID?

    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        label: String = "Wake Up",
        hour: Int = 7,
        minute: Int = 0,
        repeatDays: [Weekday] = [],
        isEnabled: Bool = true,
        soundName: String = "default",
        snoozePolicy: EmergencySnoozePolicy = .strict,
        focusDuration: FocusBlockDuration = .thirty,
        focusBlockEnabled: Bool = true
    ) {
        self.id = id
        self.label = label
        self.hour = hour
        self.minute = minute
        self.repeatDays = repeatDays
        self.isEnabled = isEnabled
        self.soundName = soundName
        self.snoozePolicyRaw = snoozePolicy.rawValue
        self.focusDurationRaw = focusDuration.rawValue
        self.focusBlockEnabled = focusBlockEnabled
        self.alarmKitID = nil
        self.createdAt = .now
        self.updatedAt = .now
    }
}

// MARK: - Derived accessors

extension AlarmModel {
    var snoozePolicy: EmergencySnoozePolicy {
        get { EmergencySnoozePolicy(rawValue: snoozePolicyRaw) ?? .strict }
        set { snoozePolicyRaw = newValue.rawValue }
    }

    var focusDuration: FocusBlockDuration {
        get { FocusBlockDuration(rawValue: focusDurationRaw) ?? .thirty }
        set { focusDurationRaw = newValue.rawValue }
    }

    var isRepeating: Bool { !repeatDays.isEmpty }

    /// Formatted wake time for display, respecting the user's 12/24h setting.
    var displayTime: String {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let date = Calendar.current.date(from: components) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    /// Human-readable repeat summary ("Weekdays", "Every day", "Mon, Wed, Fri").
    var repeatSummary: String {
        guard isRepeating else { return "One time" }
        let set = Set(repeatDays)
        if set == Set(Weekday.allCases) { return "Every day" }
        if set == Set(Weekday.weekdays) { return "Weekdays" }
        if set == Set(Weekday.weekend) { return "Weekends" }
        return repeatDays
            .sorted { $0.rawValue < $1.rawValue }
            .map(\.shortSymbol)
            .joined(separator: " ")
    }
}
