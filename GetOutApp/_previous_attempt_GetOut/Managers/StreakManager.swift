//
//  StreakManager.swift
//  GetOut
//
//  Derives and updates the wake streak. A streak counts consecutive calendar
//  days with at least one "clean" wake — cleared by NFC on the first try with no
//  emergency snoozes. Any day with a snooze-assisted clear breaks it.
//

import Foundation
import SwiftData

@MainActor
struct StreakManager {
    let context: ModelContext

    /// Records a wake event and updates the profile's streak counters.
    /// Returns the updated current streak.
    @discardableResult
    func recordWake(
        alarmID: UUID,
        wasCleanWake: Bool,
        emergencySnoozesUsed: Int,
        timeToClear: TimeInterval
    ) -> Int {
        let event = WakeEvent(
            alarmID: alarmID,
            wasCleanWake: wasCleanWake,
            emergencySnoozesUsed: emergencySnoozesUsed,
            timeToClear: timeToClear
        )
        context.insert(event)

        let profile = context.loadOrCreateProfile()
        let today = Calendar.current.startOfDay(for: .now)

        if wasCleanWake {
            extendStreak(profile: profile, today: today)
        } else {
            // A snooze-assisted clear resets the streak immediately.
            profile.currentStreak = 0
            profile.lastSuccessfulWakeDay = nil
        }

        try? context.save()
        return profile.currentStreak
    }

    private func extendStreak(profile: UserProfile, today: Date) {
        let calendar = Calendar.current

        if let last = profile.lastSuccessfulWakeDay {
            let lastDay = calendar.startOfDay(for: last)
            if calendar.isDate(lastDay, inSameDayAs: today) {
                // Already counted today; nothing to extend.
                return
            }
            let dayGap = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if dayGap == 1 {
                profile.currentStreak += 1
            } else {
                // Missed a day — restart at 1 for today.
                profile.currentStreak = 1
            }
        } else {
            profile.currentStreak = 1
        }

        profile.lastSuccessfulWakeDay = today
        profile.longestStreak = max(profile.longestStreak, profile.currentStreak)
    }

    /// Recomputes whether the streak is still "alive" given the current date.
    /// If more than one day has passed since the last clean wake, the visible
    /// streak should read as broken. Call on app launch.
    func reconcile() {
        let profile = context.loadOrCreateProfile()
        guard let last = profile.lastSuccessfulWakeDay else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let gap = calendar.dateComponents([.day], from: last, to: today).day ?? 0
        if gap > 1 {
            profile.currentStreak = 0
            profile.lastSuccessfulWakeDay = nil
            try? context.save()
        }
    }
}
