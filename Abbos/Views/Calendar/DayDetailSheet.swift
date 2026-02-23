import SwiftUI

struct DayDetailSheet: View {
    let date: Date
    let subscriptions: [Subscription]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if subscriptions.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "calendar.badge.checkmark")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("Ingen trekk denne dagen")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        Section {
                            ForEach(subscriptions, id: \.id) { sub in
                                HStack(spacing: 12) {
                                    ServiceIconView(
                                        iconName: sub.iconName ?? sub.category.iconName,
                                        colorHex: sub.colorHex,
                                        size: 40
                                    )

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sub.name)
                                            .font(.subheadline.weight(.medium))
                                        Text(sub.category.displayName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Text(CurrencyFormatter.formatShort(sub.price, currency: sub.currency))
                                        .font(.subheadline.weight(.semibold))
                                }
                            }
                        } header: {
                            HStack {
                                Text("Trekk")
                                Spacer()
                                Text("Totalt: \(CurrencyFormatter.formatShort(totalAmount))")
                                    .font(.caption)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(date.norwegianFormatted)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ferdig") { dismiss() }
                }
            }
        }
    }

    private var totalAmount: Decimal {
        subscriptions.reduce(Decimal.zero) { $0 + $1.price }
    }
}
