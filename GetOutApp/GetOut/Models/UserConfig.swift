import Foundation
import SwiftData
import FamilyControls

/// How long the post-alarm Focus Block shields the selected apps.
enum FocusBlockDuration: Int, Codable, CaseIterable, Identifiable {
    case thirtyMinutes = 30
    case fortyFiveMinutes = 45
    case oneHour = 60

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .thirtyMinutes: "30 min"
        case .fortyFiveMinutes: "45 min"
        case .oneHour: "1 hour"
        }
    }
}

/// Singleton settings row: onboarding state, motivation stats, the emergency
/// snooze policy, and the post-alarm Focus Block configuration.
@Model
final class UserConfig {
    var hasCompletedOnboarding: Bool
    /// Self-reported minutes wasted in bed per morning, from the onboarding calculator.
    var minutesWastedInBed: Int
    /// Emergency snoozes allowed per alarm session. 0 = hardcore mode.
    var maxEmergencySnoozes: Int
    var focusBlockEnabled: Bool
    var focusBlockMinutes: Int
    /// JSON-encoded `FamilyActivitySelection` of the apps to shield after waking.
    var shieldedSelectionData: Data?

    init() {
        self.hasCompletedOnboarding = false
        self.minutesWastedInBed = 20
        self.maxEmergencySnoozes = 1
        self.focusBlockEnabled = false
        self.focusBlockMinutes = FocusBlockDuration.thirtyMinutes.rawValue
        self.shieldedSelectionData = nil
    }

    var focusBlockDuration: FocusBlockDuration {
        get { FocusBlockDuration(rawValue: focusBlockMinutes) ?? .thirtyMinutes }
        set { focusBlockMinutes = newValue.rawValue }
    }

    var shieldedSelection: FamilyActivitySelection {
        get {
            guard let shieldedSelectionData else { return FamilyActivitySelection() }
            return (try? JSONDecoder().decode(FamilyActivitySelection.self, from: shieldedSelectionData))
                ?? FamilyActivitySelection()
        }
        set { shieldedSelectionData = try? JSONEncoder().encode(newValue) }
    }

    var isHardcore: Bool { maxEmergencySnoozes == 0 }

    // MARK: Motivation projections

    var projectedHoursSavedPerMonth: Double {
        Double(minutesWastedInBed) * 30.0 / 60.0
    }

    var projectedHoursSavedPerYear: Double {
        Double(minutesWastedInBed) * 365.0 / 60.0
    }

    /// Full waking days reclaimed per year (16h awake ≈ one usable day).
    var projectedDaysReclaimedPerYear: Double {
        projectedHoursSavedPerYear / 16.0
    }

    // MARK: Singleton access

    static func fetchOrCreate(in context: ModelContext) -> UserConfig {
        if let existing = try? context.fetch(FetchDescriptor<UserConfig>()).first {
            return existing
        }
        let fresh = UserConfig()
        context.insert(fresh)
        return fresh
    }
}
