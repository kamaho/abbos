import SwiftUI
import SwiftData

@main
struct AbbosApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var premiumManager = PremiumManager()
    @StateObject private var syncManager = SyncManager()

    var body: some Scene {
        WindowGroup {
            Group {
                if authService.isAuthenticated {
                    MainTabView()
                        .environmentObject(authService)
                        .environmentObject(premiumManager)
                        .environmentObject(syncManager)
                } else {
                    OnboardingView()
                        .environmentObject(authService)
                }
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            Subscription.self,
            PaymentEvent.self,
            UserProfile.self,
        ])
    }
}
