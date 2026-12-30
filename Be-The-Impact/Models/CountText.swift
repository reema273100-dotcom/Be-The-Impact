import Foundation

/// Labels that sit under a large number, so the number itself is left out. Arabic
/// needs a different word for 1, 2, 3 to 10, and 11 or more.
enum CountText {
    static func daysInARow(_ count: Int) -> String {
        guard AppText.language == .arabic else { return count == 1 ? "day in a row" : "days in a row" }
        return switch count {
        case 1: "يوم متتالٍ"
        case 2: "يومان متتاليان"
        case 3...10: "أيام متتالية"
        default: "يومًا متتاليًا"
        }
    }

    /// "days practiced this month", or "days practiced in November" for another month.
    static func daysPracticed(_ count: Int, in month: Date) -> String {
        let locale = Locale.current
        let isThisMonth = Calendar.current.isDate(month, equalTo: .now, toGranularity: .month)
        let name = month.formatted(.dateTime.month(.wide).locale(locale))

        guard AppText.language == .arabic else {
            return (count == 1 ? "day practiced " : "days practiced ") + (isThisMonth ? "this month" : "in \(name)")
        }
        let days = switch count {
        case 0, 1: "يوم تدرّبت فيه"
        case 2: "يومان تدرّبت فيهما"
        case 3...10: "أيام تدرّبت فيها"
        default: "يومًا تدرّبت فيها"
        }
        return days + " " + (isThisMonth ? "هذا الشهر" : "في \(name)")
    }
}
