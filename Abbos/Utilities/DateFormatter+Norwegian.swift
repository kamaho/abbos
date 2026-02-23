import Foundation

extension DateFormatter {
    static let norwegian: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.dateFormat = "d. MMMM yyyy"
        return formatter
    }()

    static let norwegianShort: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.dateFormat = "d. MMM"
        return formatter
    }()

    static let norwegianDayMonth: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.dateFormat = "d. MMMM"
        return formatter
    }()

    static let norwegianWeekday: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    static let iso8601Date: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

extension Date {
    var norwegianFormatted: String {
        DateFormatter.norwegian.string(from: self)
    }

    var norwegianShort: String {
        DateFormatter.norwegianShort.string(from: self)
    }

    var daysFromNow: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: self)).day ?? 0
    }

    var relativeNorwegian: String {
        let days = daysFromNow
        switch days {
        case ..<0: return "Forfalt"
        case 0: return "I dag"
        case 1: return "I morgen"
        case 2...6: return "Om \(days) dager"
        case 7: return "Om 1 uke"
        default: return norwegianShort
        }
    }
}
