import Foundation
import Observation

/// Top-level coordinator: owns the long-lived services and boots them once.
/// Which surface is on screen is derived in `RootView` — the alarm takeover
/// always wins, including on a cold launch mid-alarm.
@MainActor
@Observable
final class AppState {
    let alarmService = AlarmService()
    let focusShield = FocusShieldService()

    private var hasBootstrapped = false

    /// Idempotent launch work: start mirroring the system alarm table (which
    /// also restores a ringing alarm into the takeover) and reconcile any
    /// in-flight Focus Block.
    func bootstrap() {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true
        alarmService.startObserving()
        focusShield.restoreIfNeeded()
    }
}
