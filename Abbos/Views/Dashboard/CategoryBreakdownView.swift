import SwiftUI

struct CategoryBreakdownView: View {
    let breakdown: [(category: SubscriptionCategory, amount: Decimal)]
    let total: Decimal

    var body: some View {
        VStack(spacing: 12) {
            ForEach(breakdown, id: \.category) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.category.iconName)
                        .font(.subheadline)
                        .foregroundStyle(item.category.color)
                        .frame(width: 28)

                    Text(item.category.displayName)
                        .font(.subheadline)

                    Spacer()

                    Text(CurrencyFormatter.formatShort(item.amount))
                        .font(.subheadline.weight(.medium))
                }

                GeometryReader { geo in
                    let fraction = total > 0 ? CGFloat(truncating: (item.amount / total) as NSDecimalNumber) : 0

                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray5))
                            .frame(height: 6)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(item.category.color)
                            .frame(width: geo.size.width * min(fraction, 1.0), height: 6)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}
