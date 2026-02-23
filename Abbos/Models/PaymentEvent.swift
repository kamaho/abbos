import Foundation
import SwiftData

@Model
final class PaymentEvent {
    var id: UUID
    var subscriptionId: UUID
    var userId: UUID
    var date: Date
    var amount: Decimal
    var currency: String
    var status: PaymentStatus
    var notes: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        subscriptionId: UUID,
        userId: UUID,
        date: Date,
        amount: Decimal,
        currency: String = "NOK",
        status: PaymentStatus = .scheduled,
        notes: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.subscriptionId = subscriptionId
        self.userId = userId
        self.date = date
        self.amount = amount
        self.currency = currency
        self.status = status
        self.notes = notes
        self.createdAt = createdAt
    }
}

enum PaymentStatus: String, Codable {
    case scheduled = "scheduled"
    case paid = "paid"
    case skipped = "skipped"
    case failed = "failed"

    var displayName: String {
        switch self {
        case .scheduled: return "Planlagt"
        case .paid: return "Betalt"
        case .skipped: return "Hoppet over"
        case .failed: return "Feilet"
        }
    }
}
