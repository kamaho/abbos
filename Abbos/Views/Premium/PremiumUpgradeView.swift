import SwiftUI

struct PremiumUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var premiumManager: PremiumManager

    @State private var isLoading = false
    @State private var errorMessage: String?

    private let features: [(icon: String, title: String, description: String)] = [
        ("infinity", "Ubegrensede abonnementer", "Legg til sa mange abonnementer du vil"),
        ("chart.pie", "Detaljert fordeling", "Se noyaktig hvor pengene gar per kategori"),
        ("clock.arrow.circlepath", "Betalingshistorikk", "Full oversikt over alle betalinger"),
        ("bell.badge", "Egendefinerte varsler", "Velg antall dager for varsling"),
        ("square.and.arrow.up", "Eksporter data", "Last ned abonnementer som CSV"),
        ("rectangle.on.rectangle", "Widgets", "Se abonnementene rett pa hjemskjermen"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    featuresSection
                    pricingSection

                    if let error = errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .padding(24)
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Lukk") { dismiss() }
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)

            Text("Oppgrader til Premium")
                .font(.title2.bold())

            Text("Fa tilgang til alle funksjoner og ta full kontroll over abonnementene dine")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var featuresSection: some View {
        VStack(spacing: 0) {
            ForEach(features, id: \.title) { feature in
                HStack(spacing: 16) {
                    Image(systemName: feature.icon)
                        .font(.title3)
                        .foregroundStyle(.blue)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title)
                            .font(.subheadline.weight(.medium))
                        Text(feature.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "checkmark")
                        .foregroundStyle(.green)
                }
                .padding(.vertical, 12)

                if feature.title != features.last?.title {
                    Divider()
                }
            }
        }
        .padding(.horizontal, 16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    private var pricingSection: some View {
        VStack(spacing: 12) {
            PricingButton(
                title: "Manedlig",
                price: "49 kr/mnd",
                isPopular: false,
                isLoading: isLoading
            ) {
                await checkout(priceId: StripeService.monthlyPriceId)
            }

            PricingButton(
                title: "Arlig",
                price: "349 kr/ar",
                subtitle: "Spar 239 kr",
                isPopular: true,
                isLoading: isLoading
            ) {
                await checkout(priceId: StripeService.yearlyPriceId)
            }
        }
    }

    private func checkout(priceId: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let url = try await StripeService.shared.createCheckoutURL(priceId: priceId)
            await MainActor.run {
                UIApplication.shared.open(url)
            }
        } catch {
            errorMessage = "Kunne ikke starte betaling: \(error.localizedDescription)"
        }
        isLoading = false
    }
}

struct PricingButton: View {
    let title: String
    let price: String
    var subtitle: String? = nil
    let isPopular: Bool
    let isLoading: Bool
    let action: () async -> Void

    var body: some View {
        Button {
            Task { await action() }
        } label: {
            VStack(spacing: 6) {
                if isPopular {
                    Text("ANBEFALT")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.blue)
                        .cornerRadius(4)
                }

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline)
                        if let subtitle {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(.green)
                        }
                    }

                    Spacer()

                    if isLoading {
                        ProgressView()
                    } else {
                        Text(price)
                            .font(.headline)
                    }
                }
            }
            .padding(16)
            .background(isPopular ? Color.blue.opacity(0.15) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isPopular ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}
