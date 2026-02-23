import SwiftUI
import SwiftData

struct SubscriptionDetailView: View {
    let subscription: Subscription

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var syncManager: SyncManager
    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet = false
    @State private var showDeleteAlert = false

    @Query private var paymentEvents: [PaymentEvent]

    init(subscription: Subscription) {
        self.subscription = subscription
        let subId = subscription.id
        _paymentEvents = Query(filter: #Predicate<PaymentEvent> { $0.subscriptionId == subId },
                              sort: [SortDescriptor(\.date, order: .reverse)])
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                infoSection
                actionsSection
                if !paymentEvents.isEmpty {
                    historySection
                }
            }
            .padding()
        }
        .navigationTitle(subscription.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Rediger") {
                    showEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            AddSubscriptionSheet(editing: subscription)
        }
        .alert("Slett abonnement", isPresented: $showDeleteAlert) {
            Button("Slett", role: .destructive) {
                deleteSubscription()
            }
            Button("Avbryt", role: .cancel) {}
        } message: {
            Text("Er du sikker på at du vil slette \(subscription.name)?")
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            ServiceIconView(
                iconName: subscription.iconName ?? subscription.category.iconName,
                colorHex: subscription.colorHex,
                size: 64
            )

            Text(subscription.name)
                .font(.title2.bold())

            StatusBadge(status: subscription.status)

            HStack(spacing: 4) {
                Text(CurrencyFormatter.format(subscription.price, currency: subscription.currency))
                    .font(.title.bold())
                Text("/ \(subscription.cadence.displayName.lowercased())")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    private var infoSection: some View {
        VStack(spacing: 0) {
            InfoRow(label: "Neste trekk", value: subscription.nextPaymentDate.norwegianFormatted)
            Divider()
            InfoRow(label: "Dager til trekk", value: "\(subscription.daysUntilNextPayment) dager")
            Divider()
            InfoRow(label: "Per måned", value: CurrencyFormatter.formatShort(subscription.monthlyEquivalent))
            Divider()
            InfoRow(label: "Per år", value: CurrencyFormatter.formatShort(subscription.yearlyEquivalent))
            Divider()
            InfoRow(label: "Kategori", value: subscription.category.displayName)
            if let notes = subscription.notes {
                Divider()
                InfoRow(label: "Notater", value: notes)
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var actionsSection: some View {
        VStack(spacing: 8) {
            if let url = subscription.manageURL, let manageURL = URL(string: url) {
                Link(destination: manageURL) {
                    Label("Administrer abonnement", systemImage: "safari")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            }

            Button {
                togglePause()
            } label: {
                Label(
                    subscription.status == .paused ? "Aktiver" : "Sett på pause",
                    systemImage: subscription.status == .paused ? "play.circle" : "pause.circle"
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            if subscription.status != .cancelled {
                Button {
                    cancelSubscription()
                } label: {
                    Label("Marker som kansellert", systemImage: "xmark.circle")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundStyle(.orange)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
            }

            Button {
                showDeleteAlert = true
            } label: {
                Label("Slett abonnement", systemImage: "trash")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(.red)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Betalingshistorikk")
                .font(.headline)

            ForEach(paymentEvents, id: \.id) { event in
                HStack {
                    VStack(alignment: .leading) {
                        Text(event.date.norwegianFormatted)
                            .font(.subheadline)
                        Text(event.status.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(CurrencyFormatter.formatShort(event.amount, currency: event.currency))
                        .font(.subheadline.weight(.medium))
                }
                .padding(.vertical, 6)

                if event.id != paymentEvents.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func togglePause() {
        subscription.status = subscription.status == .paused ? .active : .paused
        subscription.updatedAt = .now
        Task { try? await syncManager.pushToServer(subscription) }
    }

    private func cancelSubscription() {
        subscription.status = .cancelled
        subscription.updatedAt = .now
        Task { try? await syncManager.pushToServer(subscription) }
    }

    private func deleteSubscription() {
        let id = subscription.id
        modelContext.delete(subscription)
        Task { try? await syncManager.deleteFromServer(id) }
        NotificationManager.shared.cancelNotification(for: id)
        dismiss()
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}
