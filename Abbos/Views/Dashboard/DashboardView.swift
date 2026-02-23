import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var syncManager: SyncManager
    @EnvironmentObject var premiumManager: PremiumManager

    @Query(filter: #Predicate<Subscription> { $0.status == .active })
    private var subscriptions: [Subscription]

    @StateObject private var viewModel = DashboardViewModel()
    @State private var showSettings = false
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    kpiSection
                    upcomingSection
                    categorySection
                }
                .padding()
            }
            .background(Color(.systemBackground))
            .navigationTitle("Abbos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showAddSheet) {
                AddSubscriptionSheet()
            }
            .overlay(alignment: .bottomTrailing) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(.blue)
                        .clipShape(Circle())
                        .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
                }
                .padding(24)
            }
            .onAppear {
                viewModel.refresh(subscriptions: subscriptions)
            }
            .onChange(of: subscriptions.count) {
                viewModel.refresh(subscriptions: subscriptions)
            }
            .task {
                await premiumManager.refreshStatus()
                if let userId = authService.currentUserId {
                    try? await syncManager.pullFromServer(modelContext: modelContext, userId: userId)
                }
            }
        }
    }

    private var kpiSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                KPICardView(
                    title: "Per måned",
                    value: CurrencyFormatter.formatShort(viewModel.totalMonthly),
                    icon: "calendar",
                    color: .blue
                )

                KPICardView(
                    title: "Per år",
                    value: CurrencyFormatter.formatShort(viewModel.totalYearly),
                    icon: "calendar.badge.clock",
                    color: .purple
                )

                KPICardView(
                    title: "Aktive",
                    value: "\(viewModel.activeCount)",
                    icon: "checkmark.circle",
                    color: .green
                )

                KPICardView(
                    title: "Neste 7 dager",
                    value: "\(CurrencyFormatter.formatShort(viewModel.next7DaysTotal)) (\(viewModel.next7DaysCount))",
                    icon: "clock",
                    color: .orange
                )
            }
        }
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kommende trekk")
                .font(.headline)

            if viewModel.upcomingPayments.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.checkmark",
                    title: "Ingen kommende trekk",
                    subtitle: "Legg til abonnementer for å se kommende betalinger"
                )
            } else {
                UpcomingPaymentsView(payments: viewModel.upcomingPayments)
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fordeling per kategori")
                .font(.headline)

            if viewModel.categoryBreakdown.isEmpty {
                EmptyStateView(
                    icon: "chart.pie",
                    title: "Ingen data ennå",
                    subtitle: "Legg til abonnementer for å se fordelingen"
                )
            } else {
                CategoryBreakdownView(breakdown: viewModel.categoryBreakdown, total: viewModel.totalMonthly)
            }
        }
    }
}
