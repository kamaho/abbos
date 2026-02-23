import SwiftUI
import SwiftData

struct QuickAddView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var syncManager: SyncManager
    @EnvironmentObject var authService: AuthService

    @State private var selectedServices: Set<String> = []
    @State private var searchText = ""

    private let services = ServiceDatabase.shared.services

    private var filteredServices: [NorwegianService] {
        if searchText.isEmpty { return services }
        return ServiceDatabase.shared.search(searchText)
    }

    private var groupedServices: [(String, [NorwegianService])] {
        let grouped = Dictionary(grouping: filteredServices) { $0.subscriptionCategory.displayName }
        return grouped.sorted { $0.key < $1.key }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Velg tjenester du abonnerer på")
                    .font(.headline)
                    .padding()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(groupedServices, id: \.0) { category, services in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(category)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal)

                                LazyVGrid(columns: [
                                    GridItem(.adaptive(minimum: 100), spacing: 12)
                                ], spacing: 12) {
                                    ForEach(services) { service in
                                        ServiceChip(
                                            service: service,
                                            isSelected: selectedServices.contains(service.id)
                                        ) {
                                            if selectedServices.contains(service.id) {
                                                selectedServices.remove(service.id)
                                            } else {
                                                selectedServices.insert(service.id)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical)
                }
                .searchable(text: $searchText, prompt: "Søk etter tjenester")
            }
            .navigationTitle("Legg til abonnementer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hopp over") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Legg til (\(selectedServices.count))") {
                        addSelected()
                        dismiss()
                    }
                    .disabled(selectedServices.isEmpty)
                }
            }
        }
    }

    private func addSelected() {
        guard let userId = authService.currentUserId else { return }

        for serviceId in selectedServices {
            guard let service = ServiceDatabase.shared.service(byId: serviceId) else { continue }

            let subscription = Subscription(
                userId: userId,
                name: service.name,
                category: service.subscriptionCategory,
                price: service.defaultPrice,
                cadence: service.subscriptionCadence,
                nextPaymentDate: Calendar.current.date(byAdding: .month, value: 1, to: .now) ?? .now,
                manageURL: service.manageURL,
                colorHex: service.colorHex,
                iconName: service.iconName
            )

            modelContext.insert(subscription)

            Task {
                try? await syncManager.pushToServer(subscription)
            }
        }
    }
}

struct ServiceChip: View {
    let service: NorwegianService
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ServiceIconView(
                    iconName: service.iconName,
                    colorHex: service.colorHex,
                    size: 36
                )

                Text(service.name)
                    .font(.caption2)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
