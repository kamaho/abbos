import SwiftUI
import SwiftData

struct AddSubscriptionSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var syncManager: SyncManager
    @EnvironmentObject var premiumManager: PremiumManager

    @StateObject private var viewModel = AddSubscriptionViewModel()

    let editing: Subscription?

    init(editing: Subscription? = nil) {
        self.editing = editing
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isManualEntry {
                    formView
                } else {
                    serviceSearchView
                }
            }
            .navigationTitle(editing != nil ? "Rediger" : "Nytt abonnement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") { dismiss() }
                }
                if viewModel.isManualEntry {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Lagre") {
                            save()
                            dismiss()
                        }
                        .disabled(viewModel.name.isEmpty || viewModel.price == 0)
                    }
                }
            }
            .onAppear {
                if let editing {
                    viewModel.loadFromSubscription(editing)
                }
            }
        }
    }

    private var serviceSearchView: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    Button {
                        viewModel.startManualEntry()
                    } label: {
                        Label("Legg til manuelt", systemImage: "plus.circle")
                    }
                }

                Section("Populare tjenester") {
                    ForEach(viewModel.searchResults) { service in
                        Button {
                            viewModel.selectService(service)
                        } label: {
                            HStack(spacing: 12) {
                                ServiceIconView(
                                    iconName: service.iconName,
                                    colorHex: service.colorHex,
                                    size: 36
                                )

                                VStack(alignment: .leading) {
                                    Text(service.name)
                                        .font(.subheadline.weight(.medium))
                                    Text("\(CurrencyFormatter.formatShort(service.defaultPrice))/\(service.subscriptionCadence.displayName.lowercased())")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Sok etter tjenester")
        }
    }

    private var formView: some View {
        Form {
            Section("Informasjon") {
                TextField("Navn", text: $viewModel.name)

                HStack {
                    Text("Pris")
                    Spacer()
                    TextField("0", text: $viewModel.priceString)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    Text("kr")
                        .foregroundStyle(.secondary)
                }

                Picker("Frekvens", selection: $viewModel.cadence) {
                    ForEach(Cadence.allCases) { cadence in
                        Text(cadence.displayName).tag(cadence)
                    }
                }

                Picker("Kategori", selection: $viewModel.category) {
                    ForEach(SubscriptionCategory.allCases) { category in
                        Label(category.displayName, systemImage: category.iconName)
                            .tag(category)
                    }
                }
            }

            Section("Datoer") {
                DatePicker("Neste trekk", selection: $viewModel.nextPaymentDate, displayedComponents: .date)
                    .environment(\.locale, Locale(identifier: "nb_NO"))

                Picker("Status", selection: $viewModel.status) {
                    ForEach(SubscriptionStatus.allCases) { status in
                        Text(status.displayName).tag(status)
                    }
                }
            }

            Section("Valgfritt") {
                TextField("Notater", text: $viewModel.notes, axis: .vertical)
                    .lineLimit(2...4)

                TextField("Administrer-URL", text: $viewModel.manageURL)
                    .keyboardType(.URL)
                    .autocapitalization(.none)

                Stepper("Varsel \(viewModel.notifyDaysBefore) dag\(viewModel.notifyDaysBefore == 1 ? "" : "er") for",
                       value: $viewModel.notifyDaysBefore, in: 1...14)
            }

            if viewModel.selectedService != nil {
                Section {
                    HStack {
                        Text("Farve")
                        Spacer()
                        Circle()
                            .fill(Color(hex: viewModel.colorHex))
                            .frame(width: 24, height: 24)
                    }
                }
            }
        }
    }

    private func save() {
        guard let userId = authService.currentUserId else { return }

        if let editing {
            viewModel.updateSubscription(editing, syncManager: syncManager)
        } else {
            viewModel.createSubscription(
                userId: userId,
                modelContext: modelContext,
                syncManager: syncManager
            )
        }
    }
}
