import Foundation
import SwiftData

@Model
final class Subscription {
    var id: UUID
    var userId: UUID
    var name: String
    var brand: String?
    var category: SubscriptionCategory
    var price: Decimal
    var currency: String
    var cadence: Cadence
    var nextPaymentDate: Date
    var firstPaymentDate: Date?
    var status: SubscriptionStatus
    var trialEndDate: Date?
    var notes: String?
    var manageURL: String?
    var colorHex: String
    var iconName: String?
    var notifyDaysBefore: Int
    var createdAt: Date
    var updatedAt: Date

    var monthlyEquivalent: Decimal {
        switch cadence {
        case .weekly: return price * 52 / 12
        case .biweekly: return price * 26 / 12
        case .monthly: return price
        case .quarterly: return price / 3
        case .biannually: return price / 6
        case .yearly: return price / 12
        }
    }

    var yearlyEquivalent: Decimal {
        monthlyEquivalent * 12
    }

    var daysUntilNextPayment: Int {
        Calendar.current.dateComponents([.day], from: .now, to: nextPaymentDate).day ?? 0
    }

    init(
        id: UUID = UUID(),
        userId: UUID,
        name: String,
        brand: String? = nil,
        category: SubscriptionCategory = .other,
        price: Decimal,
        currency: String = "NOK",
        cadence: Cadence = .monthly,
        nextPaymentDate: Date,
        firstPaymentDate: Date? = nil,
        status: SubscriptionStatus = .active,
        trialEndDate: Date? = nil,
        notes: String? = nil,
        manageURL: String? = nil,
        colorHex: String = "#0A84FF",
        iconName: String? = nil,
        notifyDaysBefore: Int = 1,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.brand = brand
        self.category = category
        self.price = price
        self.currency = currency
        self.cadence = cadence
        self.nextPaymentDate = nextPaymentDate
        self.firstPaymentDate = firstPaymentDate
        self.status = status
        self.trialEndDate = trialEndDate
        self.notes = notes
        self.manageURL = manageURL
        self.colorHex = colorHex
        self.iconName = iconName
        self.notifyDaysBefore = notifyDaysBefore
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func toSupabaseDict() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id.uuidString,
            "user_id": userId.uuidString,
            "name": name,
            "category": category.rawValue,
            "price": NSDecimalNumber(decimal: price).doubleValue,
            "currency": currency,
            "cadence": cadence.supabaseValue,
            "next_payment_date": ISO8601DateFormatter().string(from: nextPaymentDate),
            "status": status.supabaseValue,
            "color_hex": colorHex,
            "notify_days_before": notifyDaysBefore,
        ]
        if let brand { dict["brand"] = brand }
        if let firstPaymentDate { dict["first_payment_date"] = ISO8601DateFormatter().string(from: firstPaymentDate) }
        if let trialEndDate { dict["trial_end_date"] = ISO8601DateFormatter().string(from: trialEndDate) }
        if let notes { dict["notes"] = notes }
        if let manageURL { dict["manage_url"] = manageURL }
        if let iconName { dict["icon_name"] = iconName }
        return dict
    }

    func nextDate(after date: Date) -> Date {
        let calendar = Calendar.current
        switch cadence {
        case .weekly: return calendar.date(byAdding: .weekOfYear, value: 1, to: date)!
        case .biweekly: return calendar.date(byAdding: .weekOfYear, value: 2, to: date)!
        case .monthly: return calendar.date(byAdding: .month, value: 1, to: date)!
        case .quarterly: return calendar.date(byAdding: .month, value: 3, to: date)!
        case .biannually: return calendar.date(byAdding: .month, value: 6, to: date)!
        case .yearly: return calendar.date(byAdding: .year, value: 1, to: date)!
        }
    }
}
