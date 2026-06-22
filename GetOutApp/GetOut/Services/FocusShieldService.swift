import FamilyControls
import Foundation
import ManagedSettings

/// Drives the post-alarm "Focus Block": the moment the alarm is cleared by a
/// verified scan, the user's chosen apps are shielded for the configured
/// duration via the Screen Time API.
///
/// Expiry is enforced twice: an in-process timer while the app lives, and a
/// stored end date that is reconciled on every launch/foreground. A
/// DeviceActivity monitor extension will take over exact, app-independent
/// expiry in a later phase.
@MainActor
@Observable
final class FocusShieldService {
    private static let endDateKey = "focusShield.endDate"

    private let store = ManagedSettingsStore(named: ManagedSettingsStore.Name("postAlarmFocusBlock"))

    private(set) var isAuthorized: Bool
    private(set) var shieldEndDate: Date?
    private var expiryTask: Task<Void, Never>?

    var isShieldActive: Bool {
        guard let shieldEndDate else { return false }
        return shieldEndDate > .now
    }

    init() {
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
        shieldEndDate = UserDefaults.standard.object(forKey: Self.endDateKey) as? Date
    }

    func requestAuthorization() async -> Bool {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = true
        } catch {
            isAuthorized = false
        }
        return isAuthorized
    }

    /// Shields the selected apps, categories, and web domains until `minutes` from now.
    func beginBlock(selection: FamilyActivitySelection, minutes: Int) {
        guard isAuthorized else { return }
        guard !selection.applicationTokens.isEmpty
            || !selection.categoryTokens.isEmpty
            || !selection.webDomainTokens.isEmpty else { return }

        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens

        let end = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        shieldEndDate = end
        UserDefaults.standard.set(end, forKey: Self.endDateKey)
        scheduleExpiry(at: end)
    }

    func endBlock() {
        store.clearAllSettings()
        shieldEndDate = nil
        UserDefaults.standard.removeObject(forKey: Self.endDateKey)
        expiryTask?.cancel()
        expiryTask = nil
    }

    /// Reconciles shield state on launch/foreground: lifts expired shields and
    /// re-arms the in-process expiry timer for live ones.
    func restoreIfNeeded() {
        guard let shieldEndDate else { return }
        if shieldEndDate <= .now {
            endBlock()
        } else {
            scheduleExpiry(at: shieldEndDate)
        }
    }

    private func scheduleExpiry(at end: Date) {
        expiryTask?.cancel()
        expiryTask = Task { [weak self] in
            let interval = end.timeIntervalSinceNow
            if interval > 0 {
                try? await Task.sleep(for: .seconds(interval))
            }
            guard !Task.isCancelled else { return }
            self?.endBlock()
        }
    }
}
