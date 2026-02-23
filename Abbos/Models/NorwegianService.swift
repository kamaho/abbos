import Foundation

struct NorwegianService: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let defaultPrice: Decimal
    let defaultCadence: String
    let iconName: String
    let colorHex: String
    let manageURL: String?

    var subscriptionCategory: SubscriptionCategory {
        SubscriptionCategory(rawValue: category) ?? .other
    }

    var subscriptionCadence: Cadence {
        switch defaultCadence {
        case "weekly": return .weekly
        case "biweekly": return .biweekly
        case "monthly": return .monthly
        case "quarterly": return .quarterly
        case "biannually": return .biannually
        case "yearly": return .yearly
        default: return .monthly
        }
    }
}
