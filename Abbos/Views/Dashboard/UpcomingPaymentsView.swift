import SwiftUI

struct UpcomingPaymentsView: View {
    let payments: [Subscription]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(payments, id: \.id) { subscription in
                HStack(spacing: 12) {
                    ServiceIconView(
                        iconName: subscription.iconName ?? subscription.category.iconName,
                        colorHex: subscription.colorHex,
                        size: 40
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(subscription.name)
                            .font(.subheadline.weight(.medium))

                        Text(subscription.nextPaymentDate.relativeNorwegian)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(CurrencyFormatter.formatShort(subscription.price, currency: subscription.currency))
                            .font(.subheadline.weight(.semibold))

                        Text(subscription.cadence.displayName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 10)

                if subscription.id != payments.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}
