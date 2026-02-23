import Foundation

final class ServiceDatabase {
    static let shared = ServiceDatabase()

    private(set) var services: [NorwegianService] = []

    private init() {
        loadServices()
    }

    private func loadServices() {
        guard let url = Bundle.main.url(forResource: "NorwegianServices", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        services = (try? decoder.decode([NorwegianService].self, from: data)) ?? []
    }

    func search(_ query: String) -> [NorwegianService] {
        guard !query.isEmpty else { return services }
        let lowered = query.lowercased()
        return services.filter {
            $0.name.lowercased().contains(lowered) ||
            $0.category.lowercased().contains(lowered)
        }
    }

    func service(byId id: String) -> NorwegianService? {
        services.first { $0.id == id }
    }

    func services(forCategory category: String) -> [NorwegianService] {
        services.filter { $0.category == category }
    }
}
