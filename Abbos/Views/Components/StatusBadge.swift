import SwiftUI

struct StatusBadge: View {
    let status: SubscriptionStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.iconName)
                .font(.system(size: 9))
            Text(status.displayName)
                .font(.caption2.weight(.medium))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(status.color.opacity(0.15))
        .foregroundStyle(status.color)
        .cornerRadius(6)
    }
}
