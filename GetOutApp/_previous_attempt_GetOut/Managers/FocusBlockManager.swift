//
//  FocusBlockManager.swift
//  GetOut
//
//  The Screen Time (FamilyControls + ManagedSettings + DeviceActivity) layer.
//  After a successful NFC scan clears the alarm, GetOut shields a user-chosen
//  set of apps for 30/45/60 minutes so they actually start their day instead of
//  doom-scrolling back into bed.
//
//  Phase 1 covers authorization and the shield apply/clear plumbing. The
//  DeviceActivity schedule that auto-lifts the shield is finalized alongside the
//  monitor extension in Phase 2.
//

import Foundation
import Observation
import FamilyControls
import ManagedSettings
import DeviceActivity

@MainActor
@Observable
final class FocusBlockManager {

    /// Mirror of FamilyControls authorization for the UI.
    private(set) var authorizationStatus: AuthorizationStatus = .notDetermined

    /// The apps/categories the user selected to block. Persisted by the UI layer
    /// (FamilyActivitySelection is Codable) and handed back here to apply.
    var selection = FamilyActivitySelection()

    var lastError: String?

    private let store = ManagedSettingsStore(named: .getOutFocus)
    private let center = AuthorizationCenter.shared

    static let activityName = DeviceActivityName("app.getout.focus-block")

    init() {
        authorizationStatus = center.authorizationStatus
    }

    // MARK: - Authorization

    var isAuthorized: Bool { authorizationStatus == .approved }

    /// Requests FamilyControls (individual) authorization. Must be called from a
    /// foreground, user-initiated context.
    @discardableResult
    func ensureAuthorized() async -> Bool {
        if center.authorizationStatus == .approved {
            authorizationStatus = .approved
            return true
        }
        do {
            try await center.requestAuthorization(for: .individual)
            authorizationStatus = center.authorizationStatus
            return isAuthorized
        } catch {
            lastError = "Screen Time permission was declined: \(error.localizedDescription)"
            authorizationStatus = center.authorizationStatus
            return false
        }
    }

    // MARK: - Shielding

    /// Raises the shield over the selected apps for `duration`, starting now.
    func startFocusBlock(duration: FocusBlockDuration) {
        guard isAuthorized else { return }

        // Apply the shield immediately via ManagedSettings.
        store.shield.applications = selection.applicationTokens.isEmpty
            ? nil
            : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)

        // Schedule a DeviceActivity window so the shield lifts automatically when
        // the focus block ends, even if the app never returns to the foreground.
        scheduleAutoLift(after: duration)
    }

    /// Clears the shield early (e.g. user finished, or an admin override).
    func endFocusBlock() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        DeviceActivityCenter().stopMonitoring([Self.activityName])
    }

    private func scheduleAutoLift(after duration: FocusBlockDuration) {
        let now = Date()
        let end = now.addingTimeInterval(duration.seconds)
        let calendar = Calendar.current

        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents([.hour, .minute, .second], from: now),
            intervalEnd: calendar.dateComponents([.hour, .minute, .second], from: end),
            repeats: false
        )

        do {
            try DeviceActivityCenter().startMonitoring(Self.activityName, during: schedule)
        } catch {
            lastError = "Couldn't schedule the focus block: \(error.localizedDescription)"
        }
    }
}

extension ManagedSettingsStore.Name {
    /// Dedicated store so GetOut's shield never collides with other settings.
    static let getOutFocus = Self("app.getout.focus")
}
