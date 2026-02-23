import Foundation
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    @Published var isAuthorized = false

    static let shared = NotificationManager()

    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
        } catch {
            isAuthorized = false
        }
    }

    func registerForRemoteNotifications() {
        #if !targetEnvironment(simulator)
        DispatchQueue.main.async {
            // UIApplication.shared.registerForRemoteNotifications() is called in AppDelegate
        }
        #endif
    }

    func saveDeviceToken(_ token: Data) async {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        let supabase = SupabaseManager.shared.client

        do {
            let session = try await supabase.auth.session
            try await supabase
                .from("profiles")
                .update(["device_token": tokenString])
                .eq("id", value: session.user.id.uuidString)
                .execute()
        } catch {
            print("Failed to save device token: \(error)")
        }
    }

    func scheduleLocalNotification(for subscription: Subscription) {
        let content = UNMutableNotificationContent()
        content.title = "Kommende trekk"
        content.body = "\(subscription.name) trekker \(CurrencyFormatter.format(subscription.price, currency: subscription.currency)) \(subscription.notifyDaysBefore == 1 ? "i morgen" : "om \(subscription.notifyDaysBefore) dager")"
        content.sound = .default

        guard let triggerDate = Calendar.current.date(
            byAdding: .day,
            value: -subscription.notifyDaysBefore,
            to: subscription.nextPaymentDate
        ) else { return }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour],
            from: Calendar.current.date(
                bySettingHour: 8, minute: 0, second: 0, of: triggerDate
            ) ?? triggerDate
        )

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "payment-\(subscription.id.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func cancelNotification(for subscriptionId: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["payment-\(subscriptionId.uuidString)"])
    }

    func rescheduleAll(subscriptions: [Subscription]) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        for sub in subscriptions where sub.status == .active {
            scheduleLocalNotification(for: sub)
        }
    }
}
