import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var displayName: String?
    var email: String?
    var premiumStatus: PremiumStatus
    var premiumExpiresAt: Date?
    var stripeCustomerId: String?
    var notificationPreferences: NotificationPreferences
    var preferredCurrency: String
    var createdAt: Date
    var updatedAt: Date

    var isPremium: Bool {
        premiumStatus == .premium
    }

    init(
        id: UUID,
        displayName: String? = nil,
        email: String? = nil,
        premiumStatus: PremiumStatus = .free,
        premiumExpiresAt: Date? = nil,
        stripeCustomerId: String? = nil,
        notificationPreferences: NotificationPreferences = .default,
        preferredCurrency: String = "NOK",
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.displayName = displayName
        self.email = email
        self.premiumStatus = premiumStatus
        self.premiumExpiresAt = premiumExpiresAt
        self.stripeCustomerId = stripeCustomerId
        self.notificationPreferences = notificationPreferences
        self.preferredCurrency = preferredCurrency
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum PremiumStatus: String, Codable {
    case free = "free"
    case premium = "premium"
    case cancelled = "cancelled"

    var displayName: String {
        switch self {
        case .free: return "Gratis"
        case .premium: return "Premium"
        case .cancelled: return "Kansellert"
        }
    }
}

struct NotificationPreferences: Codable {
    var daysBefore: Int
    var weeklySummary: Bool

    static let `default` = NotificationPreferences(daysBefore: 1, weeklySummary: true)
}
