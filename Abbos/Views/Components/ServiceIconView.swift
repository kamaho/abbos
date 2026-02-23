import SwiftUI

struct ServiceIconView: View {
    let iconName: String
    let colorHex: String
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: colorHex).opacity(0.15))
                .frame(width: size, height: size)

            Image(systemName: iconName)
                .font(.system(size: size * 0.4))
                .foregroundStyle(Color(hex: colorHex))
        }
    }
}
