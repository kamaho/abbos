import Foundation

enum Cadence: String, Codable, CaseIterable, Identifiable {
    case weekly
    case biweekly
    case monthly
    case quarterly
    case biannually
    case yearly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekly: return "Ukentlig"
        case .biweekly: return "Annenhver uke"
        case .monthly: return "Månedlig"
        case .quarterly: return "Kvartalsvis"
        case .biannually: return "Halvårlig"
        case .yearly: return "Årlig"
        }
    }

    var supabaseValue: String { rawValue }

    var monthsMultiplier: Decimal {
        switch self {
        case .weekly: return Decimal(52) / Decimal(12)
        case .biweekly: return Decimal(26) / Decimal(12)
        case .monthly: return 1
        case .quarterly: return Decimal(1) / Decimal(3)
        case .biannually: return Decimal(1) / Decimal(6)
        case .yearly: return Decimal(1) / Decimal(12)
        }
    }
}
