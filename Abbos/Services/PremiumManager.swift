import Foundation
import SwiftData
import Supabase

@MainActor
final class PremiumManager: ObservableObject {
    @Published var isPremium = false
    @Published var premiumStatus: PremiumStatus = .free

    static let freeSubscriptionLimit = 5

    private let supabase = SupabaseManager.shared.client

    func refreshStatus() async {
        do {
            let session = try await supabase.auth.session
            let response: [String: String] = try await supabase
                .from("profiles")
                .select("premium_status")
                .eq("id", value: session.user.id.uuidString)
                .single()
                .execute()
                .value

            if let status = response["premium_status"],
               let premiumStatus = PremiumStatus(rawValue: status) {
                self.premiumStatus = premiumStatus
                self.isPremium = premiumStatus == .premium
            }
        } catch {
            // Keep cached status on failure
        }
    }

    func canAddSubscription(currentCount: Int) -> Bool {
        isPremium || currentCount < Self.freeSubscriptionLimit
    }

    func requiresPremium(for feature: PremiumFeature) -> Bool {
        !isPremium
    }
}

enum PremiumFeature {
    case unlimitedSubscriptions
    case detailedCategories
    case paymentHistory
    case customNotifications
    case exportCSV
    case widgets

    var displayName: String {
        switch self {
        case .unlimitedSubscriptions: return "Ubegrensede abonnementer"
        case .detailedCategories: return "Detaljert kategorivisning"
        case .paymentHistory: return "Betalingshistorikk"
        case .customNotifications: return "Egendefinerte varsler"
        case .exportCSV: return "Eksporter til CSV"
        case .widgets: return "Widgets"
        }
    }

    var description: String {
        switch self {
        case .unlimitedSubscriptions: return "Legg til så mange abonnementer du vil"
        case .detailedCategories: return "Se detaljert fordeling per kategori"
        case .paymentHistory: return "Full oversikt over alle betalinger"
        case .customNotifications: return "Velg antall dager før varsling"
        case .exportCSV: return "Eksporter data til CSV-fil"
        case .widgets: return "Widgets på hjemskjermen"
        }
    }

    var iconName: String {
        switch self {
        case .unlimitedSubscriptions: return "infinity"
        case .detailedCategories: return "chart.pie"
        case .paymentHistory: return "clock.arrow.circlepath"
        case .customNotifications: return "bell.badge"
        case .exportCSV: return "square.and.arrow.up"
        case .widgets: return "rectangle.on.rectangle"
        }
    }
}
