import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authService: AuthService
    @State private var currentPage = 0

    private let pages: [(icon: String, title: String, subtitle: String)] = [
        ("creditcard.and.123", "Alle abonnementer samlet", "Få full oversikt over hva du betaler for streaming, trening, forsikring og alt annet."),
        ("bell.badge", "Aldri bli overrasket", "Få varsel for trekk skjer, slik at du kan ta kontroll over økonomien."),
        ("chart.pie", "Se hvor pengene går", "Visualiser forbruket ditt per kategori og finn abonnementer du kan kutte."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()

                        Image(systemName: pages[index].icon)
                            .font(.system(size: 72))
                            .foregroundStyle(.blue)
                            .symbolRenderingMode(.hierarchical)

                        Text(pages[index].title)
                            .font(.title.bold())
                            .multilineTextAlignment(.center)

                        Text(pages[index].subtitle)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            VStack(spacing: 16) {
                if currentPage == pages.count - 1 {
                    LoginView(authService: authService)
                        .frame(height: 220)
                } else {
                    Button {
                        withAnimation {
                            currentPage += 1
                        }
                    } label: {
                        Text("Neste")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(.blue)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                    }

                    Button("Hopp over") {
                        withAnimation {
                            currentPage = pages.count - 1
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(24)
        }
    }
}
