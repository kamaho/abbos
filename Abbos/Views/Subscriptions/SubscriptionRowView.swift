import SwiftUI

struct SubscriptionRowView: View {
    let subscription: Subscription

    var body: some View {
        HStack(spacing: 12) {
            ServiceIconView(
                iconName: subscription.iconName ?? subscription.category.iconName,
                colorHex: subscription.colorHex,
                size: 44
            )

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(subscription.name)
                        .font(.subheadline.weight(.medium))

                    if subscription.status != .active {
                        StatusBadge(status: subscription.status)
                    }
                }

                Text(subscription.cadence.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(CurrencyFormatter.formatShort(subscription.price, currency: subscription.currency))
                    .font(.subheadline.weight(.semibold))

                Text(subscription.nextPaymentDate.relativeNorwegian)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
