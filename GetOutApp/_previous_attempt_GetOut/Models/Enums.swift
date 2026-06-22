//
//  Enums.swift
//  GetOut
//
//  Shared value types used across models, scheduling, and UI.
//

import Foundation

// MARK: - Weekday

/// Days of the week for repeating alarms. Backed by `Calendar`'s 1...7 convention
/// (1 == Sunday) so it round-trips cleanly through `DateComponents`.
enum Weekday: Int, Codable, CaseIterable, Identifiable, Sendable {
    case sunday = 1
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var id: Int { rawValue }

    /// Short label for compact day pickers ("M", "T", ...).
    var shortSymbol: String {
        switch self {
        case .sunday:    return "S"
        case .monday:    return "M"
        case .tuesday:   return "T"
        case .wednesday: return "W"
        case .thursday:  return "T"
        case .friday:    return "F"
        case .saturday:  return "S"
        }
    }

    /// Accessible label ("Monday").
    var fullName: String {
        Calendar.current.weekdaySymbols[rawValue - 1]
    }

    /// Convenience for the common Mon–Fri set.
    static let weekdays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday]
    static let weekend: [Weekday] = [.saturday, .sunday]
}

// MARK: - FocusBlockDuration

/// How long the post-alarm Screen Time shield stays active after a successful scan.
enum FocusBlockDuration: Int, Codable, CaseIterable, Identifiable, Sendable {
    case thirty = 30
    case fortyFive = 45
    case sixty = 60

    var id: Int { rawValue }

    var minutes: Int { rawValue }

    var seconds: TimeInterval { TimeInterval(rawValue * 60) }

    var label: String {
        switch self {
        case .thirty:    return "30 min"
        case .fortyFive: return "45 min"
        case .sixty:     return "1 hour"
        }
    }
}

// MARK: - EmergencySnoozePolicy

/// How permissive the alarm is about emergency snoozes. "Hardcore" allows none.
enum EmergencySnoozePolicy: Int, Codable, CaseIterable, Identifiable, Sendable {
    case hardcore = 0   // no escape hatch
    case strict = 1     // a single emergency snooze
    case lenient = 2    // two emergency snoozes

    var id: Int { rawValue }

    var allowance: Int { rawValue }

    var label: String {
        switch self {
        case .hardcore: return "Hardcore — 0 snoozes"
        case .strict:   return "Strict — 1 snooze"
        case .lenient:  return "Lenient — 2 snoozes"
        }
    }
}

// MARK: - AlarmRingState

/// The lifecycle of an alarm as the app understands it. Drives full-screen
/// restoration when the app is relaunched mid-alarm.
enum AlarmRingState: String, Codable, Sendable {
    case idle           // nothing firing
    case ringing        // AlarmKit alert is active; user must scan to clear
    case scanning       // NFC session is open
    case cleared        // tag matched; alarm stopped
}
