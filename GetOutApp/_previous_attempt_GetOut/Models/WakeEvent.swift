//
//  WakeEvent.swift
//  GetOut
//
//  An immutable log entry for each time an alarm is cleared. The streak tracker
//  is derived from these, and they double as a history/analytics surface.
//

import Foundation
import SwiftData

@Model
final class WakeEvent {
    @Attribute(.unique) var id: UUID

    /// The app-side alarm this event belongs to (`AlarmModel.id`).
    var alarmID: UUID

    /// When the user actually cleared the alarm.
    var clearedAt: Date

    /// True if the alarm was cleared by a valid NFC scan on the first attempt
    /// with no emergency snooze used — i.e. a "clean" wake that extends a streak.
    var wasCleanWake: Bool

    /// How many emergency snoozes were spent before clearing.
    var emergencySnoozesUsed: Int

    /// How long (seconds) the alarm rang before it was cleared. Nice for stats.
    var timeToClear: TimeInterval

    init(
        alarmID: UUID,
        clearedAt: Date = .now,
        wasCleanWake: Bool,
        emergencySnoozesUsed: Int,
        timeToClear: TimeInterval
    ) {
        self.id = UUID()
        self.alarmID = alarmID
        self.clearedAt = clearedAt
        self.wasCleanWake = wasCleanWake
        self.emergencySnoozesUsed = emergencySnoozesUsed
        self.timeToClear = timeToClear
    }
}

extension WakeEvent {
    /// The local calendar day the wake happened on (midnight), for streak grouping.
    var clearedDay: Date {
        Calendar.current.startOfDay(for: clearedAt)
    }
}
