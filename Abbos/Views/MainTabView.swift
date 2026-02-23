import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Oversikt", systemImage: "chart.bar")
                }
                .tag(0)

            CalendarView()
                .tabItem {
                    Label("Kalender", systemImage: "calendar")
                }
                .tag(1)

            SubscriptionListView()
                .tabItem {
                    Label("Abonnementer", systemImage: "list.bullet")
                }
                .tag(2)
        }
        .tint(.blue)
    }
}
