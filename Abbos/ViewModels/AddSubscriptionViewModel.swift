import Foundation
import SwiftData

@MainActor
final class AddSubscriptionViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var name = ""
    @Published var price: Decimal = 0
    @Published var cadence: Cadence = .monthly
    @Published var category: SubscriptionCategory = .other
    @Published var nextPaymentDate = Date()
    @Published var firstPaymentDate: Date?
    @Published var notes = ""
    @Published var manageURL = ""
    @Published var colorHex = "#0A84FF"
    @Published var iconName: String?
    @Published var notifyDaysBefore = 1
    @Published var status: SubscriptionStatus = .active
    @Published var trialEndDate: Date?
    @Published var selectedService: NorwegianService?
    @Published var isManualEntry = false

    var searchResults: [NorwegianService] {
        ServiceDatabase.shared.search(searchText)
    }

    var priceString: String {
        get { price == 0 ? "" : "\(price)" }
        set { price = Decimal(string: newValue.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    }

    func selectService(_ service: NorwegianService) {
        selectedService = service
        name = service.name
        price = service.defaultPrice
        cadence = service.subscriptionCadence
        category = service.subscriptionCategory
        colorHex = service.colorHex
        iconName = service.iconName
        manageURL = service.manageURL ?? ""
        isManualEntry = true
    }

    func startManualEntry() {
        selectedService = nil
        name = ""
        price = 0
        cadence = .monthly
        category = .other
        colorHex = "#0A84FF"
        iconName = nil
        isManualEntry = true
    }

    func createSubscription(userId: UUID, modelContext: ModelContext, syncManager: SyncManager) {
        let subscription = Subscription(
            userId: userId,
            name: name,
            category: category,
            price: price,
            cadence: cadence,
            nextPaymentDate: nextPaymentDate,
            firstPaymentDate: firstPaymentDate,
            status: status,
            trialEndDate: trialEndDate,
            notes: notes.isEmpty ? nil : notes,
            manageURL: manageURL.isEmpty ? nil : manageURL,
            colorHex: colorHex,
            iconName: iconName,
            notifyDaysBefore: notifyDaysBefore
        )

        modelContext.insert(subscription)

        Task {
            try? await syncManager.pushToServer(subscription)
        }

        NotificationManager.shared.scheduleLocalNotification(for: subscription)
    }

    func updateSubscription(_ subscription: Subscription, syncManager: SyncManager) {
        subscription.name = name
        subscription.price = price
        subscription.cadence = cadence
        subscription.category = category
        subscription.nextPaymentDate = nextPaymentDate
        subscription.firstPaymentDate = firstPaymentDate
        subscription.notes = notes.isEmpty ? nil : notes
        subscription.manageURL = manageURL.isEmpty ? nil : manageURL
        subscription.colorHex = colorHex
        subscription.iconName = iconName
        subscription.notifyDaysBefore = notifyDaysBefore
        subscription.status = status
        subscription.trialEndDate = trialEndDate
        subscription.updatedAt = .now

        Task {
            try? await syncManager.pushToServer(subscription)
        }

        NotificationManager.shared.scheduleLocalNotification(for: subscription)
    }

    func loadFromSubscription(_ subscription: Subscription) {
        name = subscription.name
        price = subscription.price
        cadence = subscription.cadence
        category = subscription.category
        nextPaymentDate = subscription.nextPaymentDate
        firstPaymentDate = subscription.firstPaymentDate
        notes = subscription.notes ?? ""
        manageURL = subscription.manageURL ?? ""
        colorHex = subscription.colorHex
        iconName = subscription.iconName
        notifyDaysBefore = subscription.notifyDaysBefore
        status = subscription.status
        trialEndDate = subscription.trialEndDate
        isManualEntry = true
    }
}
