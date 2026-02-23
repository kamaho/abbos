import Foundation
import SwiftData

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var totalMonthly: Decimal = 0
    @Published var totalYearly: Decimal = 0
    @Published var activeCount: Int = 0
    @Published var next7DaysTotal: Decimal = 0
    @Published var next7DaysCount: Int = 0
    @Published var upcomingPayments: [Subscription] = []
    @Published var categoryBreakdown: [(category: SubscriptionCategory, amount: Decimal)] = []

    func refresh(subscriptions: [Subscription]) {
        let active = subscriptions.filter { $0.status == .active }

        activeCount = active.count
        totalMonthly = active.reduce(Decimal.zero) { $0 + $1.monthlyEquivalent }
        totalYearly = active.reduce(Decimal.zero) { $0 + $1.yearlyEquivalent }

        let sevenDaysFromNow = Calendar.current.date(byAdding: .day, value: 7, to: .now)!
        let upcoming = active
            .filter { $0.nextPaymentDate <= sevenDaysFromNow && $0.nextPaymentDate >= Calendar.current.startOfDay(for: .now) }
        next7DaysTotal = upcoming.reduce(Decimal.zero) { $0 + $1.price }
        next7DaysCount = upcoming.count

        upcomingPayments = active
            .sorted { $0.nextPaymentDate < $1.nextPaymentDate }
            .prefix(7)
            .map { $0 }

        var breakdown: [SubscriptionCategory: Decimal] = [:]
        for sub in active {
            breakdown[sub.category, default: 0] += sub.monthlyEquivalent
        }
        categoryBreakdown = breakdown
            .map { (category: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }
}
