import SwiftUI
import SwiftData

struct SubscriptionListView: View {
    @Query private var subscriptions: [Subscription]
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var syncManager: SyncManager
    @EnvironmentObject var premiumManager: PremiumManager

    @StateObject private var viewModel = SubscriptionListViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterSection

                let filtered = viewModel.filtered(subscriptions)

                if filtered.isEmpty {
                    EmptyStateView(
                        icon: "list.bullet.rectangle",
                        title: viewModel.statusFilter == nil ? "Ingen abonnementer" : "Ingen \(viewModel.statusFilter?.displayName.lowercased() ?? "") abonnementer",
                        subtitle: "Trykk + for å legge til ditt første abonnement",
                        actionTitle: "Legg til",
                        action: { viewModel.showAddSheet = true }
                    )
                } else {
                    List {
                        ForEach(filtered, id: \.id) { subscription in
                            NavigationLink(value: subscription) {
                                SubscriptionRowView(subscription: subscription)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteSubscription(subscription)
                                } label: {
                                    Label("Slett", systemImage: "trash")
                                }

                                Button {
                                    togglePause(subscription)
                                } label: {
                                    Label(
                                        subscription.status == .paused ? "Aktiver" : "Pause",
                                        systemImage: subscription.status == .paused ? "play" : "pause"
                                    )
                                }
                                .tint(.orange)
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    cancelSubscription(subscription)
                                } label: {
                                    Label("Kanseller", systemImage: "xmark")
                                }
                                .tint(.red)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Søk etter abonnementer")
            .navigationTitle("Abonnementer")
            .navigationDestination(for: Subscription.self) { sub in
                SubscriptionDetailView(subscription: sub)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(SubscriptionListViewModel.SortOption.allCases) { option in
                            Button {
                                viewModel.sortOption = option
                            } label: {
                                HStack {
                                    Text(option.rawValue)
                                    if viewModel.sortOption == option {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddSubscriptionSheet()
            }
        }
    }

    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "Alle", isSelected: viewModel.statusFilter == nil) {
                    viewModel.statusFilter = nil
                }
                ForEach(SubscriptionStatus.allCases) { status in
                    FilterChip(title: status.displayName, isSelected: viewModel.statusFilter == status) {
                        viewModel.statusFilter = status
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func deleteSubscription(_ subscription: Subscription) {
        let id = subscription.id
        modelContext.delete(subscription)
        Task { try? await syncManager.deleteFromServer(id) }
        NotificationManager.shared.cancelNotification(for: id)
    }

    private func togglePause(_ subscription: Subscription) {
        subscription.status = subscription.status == .paused ? .active : .paused
        subscription.updatedAt = .now
        Task { try? await syncManager.pushToServer(subscription) }
    }

    private func cancelSubscription(_ subscription: Subscription) {
        subscription.status = .cancelled
        subscription.updatedAt = .now
        Task { try? await syncManager.pushToServer(subscription) }
        NotificationManager.shared.cancelNotification(for: subscription.id)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}
