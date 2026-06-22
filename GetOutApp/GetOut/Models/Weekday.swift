import Foundation

/// App-level weekday representation (1 = Sunday … 7 = Saturday) that bridges
/// to `Locale.Weekday` for AlarmKit's weekly recurrence rule.
enum Weekday: Int, Codable, CaseIterable, Identifiable, Comparable, Hashable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    var localeWeekday: Locale.Weekday {
        switch self {
        case .sunday: .sunday
        case .monday: .monday
        case .tuesday: .tuesday
        case .wednesday: .wednesday
        case .thursday: .thursday
        case .friday: .friday
        case .saturday: .saturday
        }
    }

    /// Single-letter symbol for the weekday chips ("S M T W T F S").
    var narrowSymbol: String {
        Calendar.current.veryShortWeekdaySymbols[rawValue - 1]
    }

    /// Short symbol for row subtitles ("Mon", "Tue", …).
    var shortSymbol: String {
        Calendar.current.shortWeekdaySymbols[rawValue - 1]
    }

    /// The weekday `days` later, wrapping across the week. Used when a backup
    /// alarm shifted past midnight lands on the following day.
    func advanced(by days: Int) -> Weekday {
        Weekday(rawValue: ((rawValue - 1 + days) % 7 + 7) % 7 + 1)!
    }

    static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
