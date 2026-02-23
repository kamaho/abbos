import Foundation
import SwiftData
import Supabase

@MainActor
final class SyncManager: ObservableObject {
    @Published var isSyncing = false
    @Published var lastSyncDate: Date?

    private let supabase = SupabaseManager.shared.client
    private var realtimeChannel: RealtimeChannelV2?

    func pullFromServer(modelContext: ModelContext, userId: UUID) async throws {
        isSyncing = true
        defer { isSyncing = false }

        let response: [SupabaseSubscription] = try await supabase
            .from("subscriptions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value

        let descriptor = FetchDescriptor<Subscription>(
            predicate: #Predicate { $0.userId == userId }
        )
        let localSubs = try modelContext.fetch(descriptor)
        let localById = Dictionary(uniqueKeysWithValues: localSubs.map { ($0.id, $0) })

        for remote in response {
            if let local = localById[remote.id] {
                if remote.updatedAt > local.updatedAt {
                    updateLocal(local, from: remote)
                }
            } else {
                let newSub = remote.toSubscription()
                modelContext.insert(newSub)
            }
        }

        let remoteIds = Set(response.map(\.id))
        for local in localSubs where !remoteIds.contains(local.id) {
            modelContext.delete(local)
        }

        try modelContext.save()
        lastSyncDate = .now
    }

    func pushToServer(_ subscription: Subscription) async throws {
        try await supabase
            .from("subscriptions")
            .upsert(subscription.toSupabaseDict())
            .execute()
    }

    func deleteFromServer(_ subscriptionId: UUID) async throws {
        try await supabase
            .from("subscriptions")
            .delete()
            .eq("id", value: subscriptionId.uuidString)
            .execute()
    }

    func startRealtimeSync(userId: UUID, modelContext: ModelContext) async {
        let channel = supabase.realtimeV2.channel("subscriptions-\(userId.uuidString)")

        let changes = channel.postgresChange(
            AnyAction.self,
            schema: "public",
            table: "subscriptions",
            filter: "user_id=eq.\(userId.uuidString)"
        )

        await channel.subscribe()
        self.realtimeChannel = channel

        Task {
            for await change in changes {
                try? await pullFromServer(modelContext: modelContext, userId: userId)
            }
        }
    }

    func stopRealtimeSync() async {
        if let channel = realtimeChannel {
            await supabase.realtimeV2.removeChannel(channel)
            realtimeChannel = nil
        }
    }

    private func updateLocal(_ local: Subscription, from remote: SupabaseSubscription) {
        local.name = remote.name
        local.brand = remote.brand
        local.category = SubscriptionCategory(rawValue: remote.category) ?? .other
        local.price = remote.price
        local.currency = remote.currency
        local.cadence = Cadence(rawValue: remote.cadence) ?? .monthly
        local.nextPaymentDate = remote.nextPaymentDate
        local.firstPaymentDate = remote.firstPaymentDate
        local.status = SubscriptionStatus(rawValue: remote.status) ?? .active
        local.trialEndDate = remote.trialEndDate
        local.notes = remote.notes
        local.manageURL = remote.manageUrl
        local.colorHex = remote.colorHex
        local.iconName = remote.iconName
        local.notifyDaysBefore = remote.notifyDaysBefore
        local.updatedAt = remote.updatedAt
    }
}

// Wire format for Supabase responses
struct SupabaseSubscription: Codable {
    let id: UUID
    let userId: UUID
    let name: String
    let brand: String?
    let category: String
    let price: Decimal
    let currency: String
    let cadence: String
    let nextPaymentDate: Date
    let firstPaymentDate: Date?
    let status: String
    let trialEndDate: Date?
    let notes: String?
    let manageUrl: String?
    let colorHex: String
    let iconName: String?
    let notifyDaysBefore: Int
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name, brand, category, price, currency, cadence
        case nextPaymentDate = "next_payment_date"
        case firstPaymentDate = "first_payment_date"
        case status
        case trialEndDate = "trial_end_date"
        case notes
        case manageUrl = "manage_url"
        case colorHex = "color_hex"
        case iconName = "icon_name"
        case notifyDaysBefore = "notify_days_before"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    func toSubscription() -> Subscription {
        Subscription(
            id: id,
            userId: userId,
            name: name,
            brand: brand,
            category: SubscriptionCategory(rawValue: category) ?? .other,
            price: price,
            currency: currency,
            cadence: Cadence(rawValue: cadence) ?? .monthly,
            nextPaymentDate: nextPaymentDate,
            firstPaymentDate: firstPaymentDate,
            status: SubscriptionStatus(rawValue: status) ?? .active,
            trialEndDate: trialEndDate,
            notes: notes,
            manageURL: manageUrl,
            colorHex: colorHex,
            iconName: iconName,
            notifyDaysBefore: notifyDaysBefore,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
