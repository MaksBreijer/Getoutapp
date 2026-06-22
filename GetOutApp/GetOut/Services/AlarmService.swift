@preconcurrency import AlarmKit
import Foundation
import SwiftData
import SwiftUI

/// Metadata attached to every GetOut alarm. Rendered by the Live Activity
/// widget extension in a later phase.
struct GetOutAlarmMetadata: AlarmMetadata {
    /// Distinguishes the user's real alarm from the escort alarms GetOut
    /// schedules around it.
    enum Role: String, Codable, Hashable {
        case primary
        case backup
        case escapeGuard
    }

    var role: Role

    init(role: Role = .primary) {
        self.role = role
    }
}

enum AlarmServiceError: LocalizedError {
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            "GetOut needs alarm permission to wake you up. Enable it in Settings → GetOut."
        }
    }
}

/// The AlarmKit layer: authorization, scheduling, and the anti-cheat loop.
///
/// Resilience strategy (all of it native, all of it survives a force-quit):
/// 1. AlarmKit owns the alert — sound and Lock Screen UI are presented by the
///    system and break through Silent mode and Focus, even if the app is dead.
/// 2. Every armed alarm is escorted by pre-scheduled *backup* alarms a few
///    minutes behind it. They already sit in the system's alarm table, so
///    stopping the primary from the Lock Screen only buys a short reprieve.
///    Backups are re-armed (repeating) or cancelled (one-shot) exclusively by
///    `verifiedDismiss`, i.e. only a matching NFC scan silences the morning.
/// 3. If the app is alive and observes an alarm leaving `.alerting` without a
///    verified scan, it immediately schedules a one-off *guard* alarm that
///    re-fires shortly after.
/// 4. The ID of the alarm being verified is persisted outside SwiftData, so a
///    relaunch mid-alarm drops straight back into the blocking scan screen.
@MainActor
@Observable
final class AlarmService {
    /// Minutes behind the primary alarm at which the escort backups fire.
    private static let backupOffsets = [3, 7]
    /// How long an escape (Lock Screen stop without a scan) stays silent.
    private static let guardRefireDelay: TimeInterval = 30
    /// Length of one emergency snooze.
    static let snoozeDuration: TimeInterval = 5 * 60

    private let manager = AlarmManager.shared

    private(set) var authorizationState: AlarmManager.AuthorizationState
    /// The alarm currently blasting, if any. Drives the full-screen takeover.
    private(set) var alertingAlarmID: UUID?
    /// True from the moment an alarm fires until a verified scan clears it —
    /// including across force-quit and relaunch.
    private(set) var awaitingVerification: Bool
    /// True while the user is inside an emergency snooze window.
    private(set) var isSnoozing = false
    /// Emergency snoozes burned in the current alarm session.
    private(set) var snoozesUsedThisSession: Int

    /// IDs whose dismissal was sanctioned by an NFC scan; transitions for these
    /// must not trip the escape guard.
    private var verifiedIDs: Set<UUID> = []
    private var observerTask: Task<Void, Never>?

    init() {
        authorizationState = manager.authorizationState
        awaitingVerification = Registry.pendingVerificationID != nil
        snoozesUsedThisSession = Registry.snoozesUsed
    }

    // MARK: - Authorization

    /// Resolves the AlarmKit authorization, prompting the user if undetermined.
    func ensureAuthorized() async -> Bool {
        switch manager.authorizationState {
        case .authorized:
            authorizationState = .authorized
        case .denied:
            authorizationState = .denied
        case .notDetermined:
            authorizationState = (try? await manager.requestAuthorization()) ?? .denied
        @unknown default:
            authorizationState = .denied
        }
        return authorizationState == .authorized
    }

    // MARK: - Observation & state restoration

    /// Starts mirroring the system alarm table. Call once at launch — the first
    /// element restores the takeover state if an alarm is already ringing.
    func startObserving() {
        guard observerTask == nil else { return }
        process((try? manager.alarms) ?? [])
        observerTask = Task { [weak self] in
            for await alarms in AlarmManager.shared.alarmUpdates {
                self?.process(alarms)
            }
        }
    }

    private func process(_ alarms: [Alarm]) {
        if let alerting = alarms.first(where: { $0.state == .alerting }) {
            alertingAlarmID = alerting.id
            awaitingVerification = true
            isSnoozing = false
            Registry.pendingVerificationID = alerting.id
            return
        }

        let previous = alertingAlarmID
        alertingAlarmID = nil
        guard let previous, !verifiedIDs.contains(previous) else { return }

        if alarms.first(where: { $0.id == previous })?.state == .countdown {
            // Sanctioned emergency snooze — the alarm will come back on its own.
            isSnoozing = true
            return
        }

        // The alarm left `.alerting` without a verified scan: escape attempt.
        Task { await scheduleEscapeGuard() }
    }

    // MARK: - Arming & disarming

    /// Schedules the system alarm for an item, plus its escort backups.
    func arm(_ item: AlarmItem) async throws {
        guard await ensureAuthorized() else { throw AlarmServiceError.notAuthorized }

        let configuration = configuration(
            label: item.label.isEmpty ? "Wake up" : item.label,
            schedule: schedule(hour: item.hour, minute: item.minute, weekdays: item.weekdays),
            role: .primary
        )
        _ = try await manager.schedule(id: item.id, configuration: configuration)
        await armBackups(for: item)
    }

    /// Cancels the system alarm and its backups (toggle off / delete).
    func disarm(_ item: AlarmItem) {
        disarm(primaryID: item.id)
    }

    private func disarm(primaryID: UUID) {
        try? manager.cancel(id: primaryID)
        for id in Registry.backupIDs(for: primaryID) {
            try? manager.cancel(id: id)
        }
        Registry.setBackupIDs([], for: primaryID)
    }

    private func armBackups(for item: AlarmItem) async {
        for id in Registry.backupIDs(for: item.id) {
            try? manager.cancel(id: id)
        }

        var ids: [UUID] = []
        for offset in Self.backupOffsets {
            let shifted = shiftedTime(hour: item.hour, minute: item.minute, weekdays: item.weekdays, byMinutes: offset)
            let configuration = configuration(
                label: "Still in bed? Scan the tag.",
                schedule: schedule(hour: shifted.hour, minute: shifted.minute, weekdays: shifted.weekdays),
                role: .backup
            )
            let id = UUID()
            if (try? await manager.schedule(id: id, configuration: configuration)) != nil {
                ids.append(id)
            }
        }
        Registry.setBackupIDs(ids, for: item.id)
    }

    private func scheduleEscapeGuard() async {
        let configuration = configuration(
            label: "Nice try. Scan the tag.",
            schedule: .fixed(.now.addingTimeInterval(Self.guardRefireDelay)),
            role: .escapeGuard
        )
        let id = UUID()
        if (try? await manager.schedule(id: id, configuration: configuration)) != nil {
            Registry.guardIDs.append(id)
        }
    }

    // MARK: - Dismissal

    /// The one and only sanctioned way out: called after the scanned tag
    /// matched the paired key. Silences everything, defuses the guards, and
    /// reconciles each alarm item with the system table.
    func verifiedDismiss(in context: ModelContext) async {
        let systemAlarms = (try? manager.alarms) ?? []

        // Suppress the escape guard for everything we are about to stop.
        for alarm in systemAlarms where alarm.state == .alerting || alarm.state == .countdown {
            verifiedIDs.insert(alarm.id)
        }
        if let pending = Registry.pendingVerificationID {
            verifiedIDs.insert(pending)
        }

        // Silence the current cycle (ringing alarms and pending snooze re-fires).
        for alarm in systemAlarms where alarm.state == .alerting || alarm.state == .countdown {
            try? manager.stop(id: alarm.id)
        }

        // Defuse one-off escape guards.
        for id in Registry.guardIDs {
            try? manager.cancel(id: id)
        }
        Registry.guardIDs = []

        // Reconcile every alarm item with what's left in the system table.
        let items = (try? context.fetch(FetchDescriptor<AlarmItem>())) ?? []
        let scheduledIDs = Set(((try? manager.alarms) ?? []).filter { $0.state == .scheduled }.map(\.id))
        for item in items where item.isEnabled {
            if item.isRepeating {
                // Re-arm the escorts so they lie in wait for the next occurrence
                // instead of chasing a morning that's already won.
                await armBackups(for: item)
            } else if !scheduledIDs.contains(item.id) {
                // One-shot alarm has fired and is spent.
                disarm(item)
                item.isEnabled = false
            }
        }
        try? context.save()

        Registry.pendingVerificationID = nil
        Registry.snoozesUsed = 0
        snoozesUsedThisSession = 0
        awaitingVerification = false
        isSnoozing = false
        alertingAlarmID = nil
    }

    /// Burns one emergency snooze: the alarm drops into a system countdown and
    /// re-fires after `snoozeDuration`. The session stays unverified throughout.
    func emergencySnooze() {
        guard let id = alertingAlarmID else { return }
        do {
            try manager.countdown(id: id)
            Registry.snoozesUsed += 1
            snoozesUsedThisSession = Registry.snoozesUsed
        } catch {
            // Alarm vanished between observation and snooze; the guard loop covers it.
        }
    }

    /// Failsafe for the pathological state of an unverified session with no
    /// paired tag on record (e.g. fresh install on a new phone, simulator).
    func failsafeDismiss(in context: ModelContext) async {
        await verifiedDismiss(in: context)
    }

    /// True when the session was restored after launch rather than observed live.
    var wasRestoredMidAlarm: Bool {
        awaitingVerification && alertingAlarmID == nil && !isSnoozing
    }

    // MARK: - AlarmKit plumbing

    private func configuration(
        label: String,
        schedule: Alarm.Schedule,
        role: GetOutAlarmMetadata.Role
    ) -> AlarmManager.AlarmConfiguration<GetOutAlarmMetadata> {
        // The system insists on a stop button. GetOut labels it honestly —
        // pressing it without scanning only summons the escape guard / backups.
        // Phase 2 swaps the secondary slot in with a LiveActivityIntent that
        // launches directly into the in-app scanner.
        let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: label),
            stopButton: AlarmButton(
                text: "Open & Scan Tag",
                textColor: .black,
                systemImageName: "wave.3.right.circle.fill"
            )
        )
        let countdown = AlarmPresentation.Countdown(
            title: "Emergency snooze — stay ready",
            pauseButton: nil
        )
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert, countdown: countdown),
            metadata: GetOutAlarmMetadata(role: role),
            tintColor: .sunshine
        )
        return AlarmManager.AlarmConfiguration(
            countdownDuration: Alarm.CountdownDuration(preAlert: nil, postAlert: Self.snoozeDuration),
            schedule: schedule,
            attributes: attributes
        )
    }

    private func schedule(hour: Int, minute: Int, weekdays: [Weekday]) -> Alarm.Schedule {
        let time = Alarm.Schedule.Relative.Time(hour: hour, minute: minute)
        let recurrence: Alarm.Schedule.Relative.Recurrence =
            weekdays.isEmpty ? .never : .weekly(weekdays.map(\.localeWeekday))
        return .relative(Alarm.Schedule.Relative(time: time, repeats: recurrence))
    }

    /// Shifts a wall-clock time forward, wrapping past midnight onto the next weekday.
    private func shiftedTime(
        hour: Int,
        minute: Int,
        weekdays: [Weekday],
        byMinutes offset: Int
    ) -> (hour: Int, minute: Int, weekdays: [Weekday]) {
        let total = hour * 60 + minute + offset
        let dayCarry = total / (24 * 60)
        let wrapped = total % (24 * 60)
        let shiftedDays = dayCarry == 0 ? weekdays : weekdays.map { $0.advanced(by: dayCarry) }
        return (wrapped / 60, wrapped % 60, shiftedDays)
    }
}

// MARK: - Durable registry

/// Tiny UserDefaults-backed registry for state that must survive a force-quit
/// but doesn't belong in SwiftData: the in-flight verification, the escort
/// alarm IDs, and the snooze count of the current session.
private enum Registry {
    private static var defaults: UserDefaults { .standard }
    private static let pendingKey = "alarm.pendingVerificationID"
    private static let guardsKey = "alarm.guardIDs"
    private static let snoozesKey = "alarm.snoozesUsed"

    static var pendingVerificationID: UUID? {
        get { defaults.string(forKey: pendingKey).flatMap(UUID.init(uuidString:)) }
        set { defaults.set(newValue?.uuidString, forKey: pendingKey) }
    }

    static var guardIDs: [UUID] {
        get { (defaults.stringArray(forKey: guardsKey) ?? []).compactMap(UUID.init(uuidString:)) }
        set { defaults.set(newValue.map(\.uuidString), forKey: guardsKey) }
    }

    static var snoozesUsed: Int {
        get { defaults.integer(forKey: snoozesKey) }
        set { defaults.set(newValue, forKey: snoozesKey) }
    }

    static func backupIDs(for primary: UUID) -> [UUID] {
        (defaults.stringArray(forKey: backupKey(primary)) ?? []).compactMap(UUID.init(uuidString:))
    }

    static func setBackupIDs(_ ids: [UUID], for primary: UUID) {
        if ids.isEmpty {
            defaults.removeObject(forKey: backupKey(primary))
        } else {
            defaults.set(ids.map(\.uuidString), forKey: backupKey(primary))
        }
    }

    private static func backupKey(_ primary: UUID) -> String {
        "alarm.backupIDs.\(primary.uuidString)"
    }
}
