//
//  AlarmScheduler.swift
//  GetOut
//
//  The authorization + scheduling layer over Apple's AlarmKit. AlarmKit alarms
//  fire natively at the system level: they break through Silent and Focus modes
//  and keep ringing even if the app is force-quit, which is exactly the
//  "un-killable" behavior GetOut needs.
//
//  Phase 1 implements authorization and schedule construction. The custom
//  stop/secondary App Intents that force the user into the NFC scan are wired in
//  Phase 2 (see `presentation(for:)` notes).
//

import Foundation
import SwiftUI
import AlarmKit
import Observation

/// Observable wrapper around `AlarmManager`. One instance is shared via the
/// SwiftUI environment.
@MainActor
@Observable
final class AlarmScheduler {

    /// Mirror of the system authorization state, kept fresh for the UI.
    private(set) var authorizationState: AlarmManager.AuthorizationState = .notDetermined

    /// Last error surfaced to the UI (e.g. authorization denied, schedule failed).
    var lastError: String?

    private let manager = AlarmManager.shared

    init() {
        authorizationState = manager.authorizationState
    }

    // MARK: - Authorization

    var isAuthorized: Bool { authorizationState == .authorized }

    /// Requests AlarmKit authorization if it hasn't been determined yet, and
    /// returns whether we end up authorized. Safe to call repeatedly.
    @discardableResult
    func ensureAuthorized() async -> Bool {
        switch manager.authorizationState {
        case .authorized:
            authorizationState = .authorized
            return true
        case .denied:
            authorizationState = .denied
            lastError = "Alarm permission is off. Enable it in Settings so GetOut can wake you."
            return false
        case .notDetermined:
            do {
                let state = try await manager.requestAuthorization()
                authorizationState = state
                return state == .authorized
            } catch {
                lastError = "Couldn't request alarm permission: \(error.localizedDescription)"
                return false
            }
        @unknown default:
            return false
        }
    }

    // MARK: - Scheduling

    /// Schedules (or reschedules) the system alarm backing an `AlarmModel`.
    /// Returns the AlarmKit id that was scheduled so the caller can persist it.
    @discardableResult
    func schedule(_ alarm: AlarmModel) async throws -> UUID {
        guard await ensureAuthorized() else {
            throw SchedulerError.notAuthorized
        }

        // Reuse the existing system id if we have one, so editing an alarm
        // updates in place rather than stacking duplicates.
        let alarmID = alarm.alarmKitID ?? alarm.id

        let metadata = GetOutAlarmMetadata(alarmModelID: alarm.id, label: alarm.label)
        let attributes = AlarmAttributes(
            presentation: presentation(for: alarm),
            metadata: metadata,
            tintColor: Theme.amber
        )

        let configuration = AlarmManager.AlarmConfiguration(
            schedule: schedule(for: alarm),
            attributes: attributes,
            // Phase 2: stopIntent / secondaryIntent route the user into the app
            // for the NFC scan instead of silently stopping the alarm.
            sound: sound(for: alarm)
        )

        do {
            _ = try await manager.schedule(id: alarmID, configuration: configuration)
            return alarmID
        } catch {
            lastError = "Failed to schedule alarm: \(error.localizedDescription)"
            throw error
        }
    }

    /// Cancels the system alarm for a model (e.g. when disabled or deleted).
    func cancel(_ alarm: AlarmModel) {
        guard let id = alarm.alarmKitID else { return }
        try? manager.cancel(id: id)
    }

    /// Stops a currently-firing alarm. Called only after a successful NFC match.
    func stopRinging(alarmKitID: UUID) {
        try? manager.stop(id: alarmKitID)
    }

    // MARK: - Schedule construction

    /// Builds an `Alarm.Schedule` from a model's time and repeat days.
    private func schedule(for alarm: AlarmModel) -> Alarm.Schedule {
        let time = Alarm.Schedule.Relative.Time(hour: alarm.hour, minute: alarm.minute)

        let recurrence: Alarm.Schedule.Relative.Recurrence
        if alarm.repeatDays.isEmpty {
            recurrence = .never
        } else {
            recurrence = .weekly(alarm.repeatDays.map(\.localeWeekday))
        }

        return .relative(.init(time: time, repeats: recurrence))
    }

    /// The Lock Screen / Dynamic Island presentation. The alert title and accent
    /// reinforce that the only way out is the tag scan.
    ///
    /// > Phase 2: the stop button is replaced with a `LiveActivityIntent` that
    /// > launches the app into the blocking scan screen rather than dismissing
    /// > the alert, so the alarm can't be swiped away from the Lock Screen.
    private func presentation(for alarm: AlarmModel) -> AlarmPresentation {
        let stopButton = AlarmButton(
            text: "Scan to Stop",
            textColor: .black,
            systemImageName: "wave.3.right.circle.fill"
        )
        let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: alarm.label),
            stopButton: stopButton
        )
        return AlarmPresentation(alert: alert)
    }

    /// Bundled alert sound. Defaults to the system alarm tone when unset.
    private func sound(for alarm: AlarmModel) -> AlertConfiguration.AlertSound {
        alarm.soundName == "default"
            ? .default
            : .named(alarm.soundName)
    }

    enum SchedulerError: LocalizedError {
        case notAuthorized

        var errorDescription: String? {
            switch self {
            case .notAuthorized:
                return "GetOut needs permission to schedule alarms."
            }
        }
    }
}

// MARK: - Weekday bridging

private extension Weekday {
    /// Maps our `Calendar`-indexed weekday to AlarmKit's `Locale.Weekday`.
    var localeWeekday: Locale.Weekday {
        switch self {
        case .sunday:    return .sunday
        case .monday:    return .monday
        case .tuesday:   return .tuesday
        case .wednesday: return .wednesday
        case .thursday:  return .thursday
        case .friday:    return .friday
        case .saturday:  return .saturday
        }
    }
}
