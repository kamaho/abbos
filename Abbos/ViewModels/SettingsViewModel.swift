import Foundation
import SwiftData

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var notifyDaysBefore: Int = 1
    @Published var weeklySummary: Bool = true
    @Published var preferredCurrency: String = "NOK"
    @Published var showDeleteConfirmation = false

    let supportedCurrencies = ["NOK", "SEK", "DKK", "EUR", "USD"]

    func loadProfile(_ profile: UserProfile?) {
        guard let profile else { return }
        notifyDaysBefore = profile.notificationPreferences.daysBefore
        weeklySummary = profile.notificationPreferences.weeklySummary
        preferredCurrency = profile.preferredCurrency
    }

    func savePreferences() async {
        let supabase = SupabaseManager.shared.client
        do {
            let session = try await supabase.auth.session
            let prefs: [String: Any] = [
                "days_before": notifyDaysBefore,
                "weekly_summary": weeklySummary,
            ]
            try await supabase
                .from("profiles")
                .update([
                    "notification_preferences": prefs,
                    "preferred_currency": preferredCurrency,
                ] as [String: Any])
                .eq("id", value: session.user.id.uuidString)
                .execute()
        } catch {
            print("Failed to save preferences: \(error)")
        }
    }

    func exportCSV(subscriptions: [Subscription]) -> String {
        var csv = "Navn,Kategori,Pris,Valuta,Frekvens,Neste trekk,Status\n"
        for sub in subscriptions {
            csv += "\"\(sub.name)\",\"\(sub.category.displayName)\",\(sub.price),\(sub.currency),\"\(sub.cadence.displayName)\",\(DateFormatter.iso8601Date.string(from: sub.nextPaymentDate)),\"\(sub.status.displayName)\"\n"
        }
        return csv
    }
}
