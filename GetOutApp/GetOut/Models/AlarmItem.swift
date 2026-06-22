import Foundation
import SwiftData

/// A user-configured wake-up alarm.
///
/// `id` doubles as the AlarmKit alarm identifier, so a SwiftData record and
/// the system alarm it spawned are always linked. The escort/backup alarms
/// that shadow this one live only in the system + a lightweight registry
/// (see `AlarmService`), never in SwiftData.
@Model
final class AlarmItem {
    @Attribute(.unique) var id: UUID
    var label: String
    var hour: Int
    var minute: Int
    /// Weekday raw values (1 = Sunday … 7 = Saturday) this alarm repeats on.
    /// Empty means a one-shot alarm firing at the next occurrence of `hour:minute`.
    var repeatDayValues: [Int]
    var isEnabled: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        label: String = "Wake up",
        hour: Int = 7,
        minute: Int = 0,
        repeatDays: [Weekday] = [],
        isEnabled: Bool = true
    ) {
        self.id = id
        self.label = label
        self.hour = hour
        self.minute = minute
        self.repeatDayValues = repeatDays.map(\.rawValue).sorted()
        self.isEnabled = isEnabled
        self.createdAt = .now
    }

    var weekdays: [Weekday] {
        get { repeatDayValues.compactMap(Weekday.init(rawValue:)).sorted() }
        set { repeatDayValues = newValue.map(\.rawValue).sorted() }
    }

    var isRepeating: Bool { !repeatDayValues.isEmpty }

    /// "07:30" / "7:30 AM" in the user's locale.
    var timeText: String {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let date = Calendar.current.date(from: components) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    /// "Once", "Every day", "Weekdays" or "Mon, Wed, Fri".
    var repeatText: String {
        let days = weekdays
        if days.isEmpty { return "Once" }
        if days.count == 7 { return "Every day" }
        if Set(days) == Set([.monday, .tuesday, .wednesday, .thursday, .friday]) { return "Weekdays" }
        if Set(days) == Set([.saturday, .sunday]) { return "Weekends" }
        return days.map(\.shortSymbol).joined(separator: ", ")
    }
}
