import SwiftUI

enum SubscriptionCategory: String, Codable, CaseIterable, Identifiable {
    case streaming = "streaming"
    case music = "music"
    case gaming = "gaming"
    case fitness = "fitness"
    case news = "news"
    case software = "software"
    case cloud = "cloud"
    case insurance = "insurance"
    case telecom = "telecom"
    case food = "food"
    case transport = "transport"
    case education = "education"
    case health = "health"
    case shopping = "shopping"
    case finance = "finance"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .streaming: return "Streaming"
        case .music: return "Musikk"
        case .gaming: return "Gaming"
        case .fitness: return "Trening"
        case .news: return "Nyheter & Medier"
        case .software: return "Programvare"
        case .cloud: return "Skylagring"
        case .insurance: return "Forsikring"
        case .telecom: return "Mobil & Internett"
        case .food: return "Mat & Drikke"
        case .transport: return "Transport"
        case .education: return "Utdanning"
        case .health: return "Helse"
        case .shopping: return "Shopping"
        case .finance: return "Finans"
        case .other: return "Annet"
        }
    }

    var iconName: String {
        switch self {
        case .streaming: return "play.tv"
        case .music: return "music.note"
        case .gaming: return "gamecontroller"
        case .fitness: return "figure.run"
        case .news: return "newspaper"
        case .software: return "app.badge"
        case .cloud: return "cloud"
        case .insurance: return "shield.checkered"
        case .telecom: return "antenna.radiowaves.left.and.right"
        case .food: return "fork.knife"
        case .transport: return "bus"
        case .education: return "graduationcap"
        case .health: return "heart"
        case .shopping: return "bag"
        case .finance: return "banknote"
        case .other: return "square.grid.2x2"
        }
    }

    var color: Color {
        switch self {
        case .streaming: return .red
        case .music: return .green
        case .gaming: return .purple
        case .fitness: return .orange
        case .news: return .blue
        case .software: return .indigo
        case .cloud: return .cyan
        case .insurance: return .teal
        case .telecom: return .mint
        case .food: return .yellow
        case .transport: return .gray
        case .education: return .brown
        case .health: return .pink
        case .shopping: return .purple
        case .finance: return .green
        case .other: return .secondary
        }
    }
}
