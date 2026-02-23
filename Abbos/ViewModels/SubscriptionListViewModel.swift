import Foundation
import SwiftData

@MainActor
final class SubscriptionListViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var statusFilter: SubscriptionStatus? = .active
    @Published var sortOption: SortOption = .nextPayment
    @Published var showAddSheet = false

    enum SortOption: String, CaseIterable, Identifiable {
        case nextPayment = "Neste trekk"
        case priceHighLow = "Pris (høy-lav)"
        case priceLowHigh = "Pris (lav-høy)"
        case name = "Navn"
        case category = "Kategori"

        var id: String { rawValue }
    }

    func filtered(_ subscriptions: [Subscription]) -> [Subscription] {
        var result = subscriptions

        if let filter = statusFilter {
            result = result.filter { $0.status == filter }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(query) ||
                ($0.brand?.lowercased().contains(query) ?? false) ||
                $0.category.displayName.lowercased().contains(query)
            }
        }

        switch sortOption {
        case .nextPayment:
            result.sort { $0.nextPaymentDate < $1.nextPaymentDate }
        case .priceHighLow:
            result.sort { $0.monthlyEquivalent > $1.monthlyEquivalent }
        case .priceLowHigh:
            result.sort { $0.monthlyEquivalent < $1.monthlyEquivalent }
        case .name:
            result.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .category:
            result.sort { $0.category.displayName < $1.category.displayName }
        }

        return result
    }
}
