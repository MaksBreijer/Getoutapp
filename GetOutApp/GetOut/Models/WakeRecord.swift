import Foundation
import SwiftData

/// One row per cleared alarm — the raw material for the streak tracker.
@Model
final class WakeRecord {
    /// Start of the day the alarm was cleared on (one record per day in practice).
    var day: Date
    var dismissedAt: Date
    /// True when the paired tag matched on the very first scan of the session.
    var firstScanSuccess: Bool
    var emergencySnoozesUsed: Int
    /// True when the alarm was still ringing when verified — false means the
    /// user escaped the alert (force-quit / system stop) and verified later.
    var clearedWhileRinging: Bool

    init(
        dismissedAt: Date = .now,
        firstScanSuccess: Bool,
        emergencySnoozesUsed: Int,
        clearedWhileRinging: Bool
    ) {
        self.day = Calendar.current.startOfDay(for: dismissedAt)
        self.dismissedAt = dismissedAt
        self.firstScanSuccess = firstScanSuccess
        self.emergencySnoozesUsed = emergencySnoozesUsed
        self.clearedWhileRinging = clearedWhileRinging
    }

    /// A "clean wake": first tap, no emergency exemptions, no escape attempts.
    var isCleanWake: Bool {
        firstScanSuccess && emergencySnoozesUsed == 0 && clearedWhileRinging
    }
}

enum StreakCalculator {
    /// Consecutive clean-wake days ending today or yesterday.
    static func currentStreak(
        records: [WakeRecord],
        calendar: Calendar = .current,
        asOf now: Date = .now
    ) -> Int {
        let cleanDays = Set(records.filter(\.isCleanWake).map { calendar.startOfDay(for: $0.day) })
        guard !cleanDays.isEmpty else { return 0 }

        var cursor = calendar.startOfDay(for: now)
        // A streak is still alive if today hasn't had its wake yet.
        if !cleanDays.contains(cursor) {
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor)!
        }

        var streak = 0
        while cleanDays.contains(cursor) {
            streak += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor)!
        }
        return streak
    }

    /// The longest clean-wake run on record.
    static func bestStreak(records: [WakeRecord], calendar: Calendar = .current) -> Int {
        let cleanDays = Set(records.filter(\.isCleanWake).map { calendar.startOfDay(for: $0.day) })
        var best = 0
        for day in cleanDays {
            // Only count from the start of each run.
            let previous = calendar.date(byAdding: .day, value: -1, to: day)!
            guard !cleanDays.contains(previous) else { continue }

            var length = 0
            var cursor = day
            while cleanDays.contains(cursor) {
                length += 1
                cursor = calendar.date(byAdding: .day, value: 1, to: cursor)!
            }
            best = max(best, length)
        }
        return best
    }
}
