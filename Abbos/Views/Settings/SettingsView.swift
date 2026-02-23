import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var premiumManager: PremiumManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query private var subscriptions: [Subscription]
    @StateObject private var viewModel = SettingsViewModel()

    @State private var showPremium = false
    @State private var showExport = false
    @State private var showDeleteAccount = false
    @State private var exportCSV = ""

    var body: some View {
        NavigationStack {
            List {
                accountSection
                premiumSection
                notificationSection
                dataSection
                aboutSection
            }
            .navigationTitle("Innstillinger")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ferdig") { dismiss() }
                }
            }
            .sheet(isPresented: $showPremium) {
                PremiumUpgradeView()
            }
            .alert("Slett konto", isPresented: $showDeleteAccount) {
                Button("Slett", role: .destructive) {
                    Task { await authService.deleteAccount() }
                }
                Button("Avbryt", role: .cancel) {}
            } message: {
                Text("Er du sikker? Alle data vil bli permanent slettet.")
            }
            .sheet(isPresented: $showExport) {
                if let url = saveCSV() {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private var accountSection: some View {
        Section("Konto") {
            if let userId = authService.currentUserId {
                HStack {
                    Text("Bruker-ID")
                    Spacer()
                    Text(userId.uuidString.prefix(8) + "...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Button("Logg ut") {
                Task { await authService.signOut() }
                dismiss()
            }
            .foregroundStyle(.red)

            Button("Slett konto") {
                showDeleteAccount = true
            }
            .foregroundStyle(.red)
        }
    }

    private var premiumSection: some View {
        Section("Premium") {
            HStack {
                Text("Status")
                Spacer()
                Text(premiumManager.premiumStatus.displayName)
                    .foregroundStyle(premiumManager.isPremium ? .green : .secondary)
            }

            if premiumManager.isPremium {
                Button("Administrer abonnement") {
                    Task {
                        if let url = try? await StripeService.shared.createPortalURL() {
                            await MainActor.run {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                }
            } else {
                Button("Oppgrader til Premium") {
                    showPremium = true
                }
                .foregroundStyle(.blue)
            }
        }
    }

    private var notificationSection: some View {
        Section("Varsler") {
            Stepper("Varsle \(viewModel.notifyDaysBefore) dag\(viewModel.notifyDaysBefore == 1 ? "" : "er") for",
                   value: $viewModel.notifyDaysBefore, in: 1...14)

            Toggle("Ukentlig oppsummering", isOn: $viewModel.weeklySummary)

            Picker("Valuta", selection: $viewModel.preferredCurrency) {
                ForEach(viewModel.supportedCurrencies, id: \.self) { currency in
                    Text(currency).tag(currency)
                }
            }
        }
        .onChange(of: viewModel.notifyDaysBefore) {
            Task { await viewModel.savePreferences() }
        }
        .onChange(of: viewModel.weeklySummary) {
            Task { await viewModel.savePreferences() }
        }
        .onChange(of: viewModel.preferredCurrency) {
            Task { await viewModel.savePreferences() }
        }
    }

    private var dataSection: some View {
        Section("Data") {
            Button {
                exportCSV = viewModel.exportCSV(subscriptions: subscriptions)
                showExport = true
            } label: {
                Label("Eksporter CSV", systemImage: "square.and.arrow.up")
            }
        }
    }

    private var aboutSection: some View {
        Section("Om Abbos") {
            HStack {
                Text("Versjon")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(.secondary)
            }

            Link(destination: URL(string: "https://abbos.no/personvern")!) {
                Label("Personvern", systemImage: "hand.raised")
            }

            Link(destination: URL(string: "https://abbos.no/vilkar")!) {
                Label("Vilkar", systemImage: "doc.text")
            }

            Button {
                let url = URL(string: "mailto:hei@abbos.no")!
                UIApplication.shared.open(url)
            } label: {
                Label("Kontakt support", systemImage: "envelope")
            }

            ShareLink(item: URL(string: "https://abbos.no")!) {
                Label("Del med en venn", systemImage: "square.and.arrow.up")
            }
        }
    }

    private func saveCSV() -> URL? {
        let csv = viewModel.exportCSV(subscriptions: subscriptions)
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("abbos-eksport.csv")
        try? csv.write(to: tempURL, atomically: true, encoding: .utf8)
        return tempURL
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
