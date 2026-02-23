import SwiftUI

enum SubscriptionStatus: String, Codable, CaseIterable, Identifiable {
    case active
    case paused
    case cancelled
    case trial

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .active: return "Aktiv"
        case .paused: return "Pauset"
        case .cancelled: return "Kansellert"
        case .trial: return "Prøveperiode"
        }
    }

    var supabaseValue: String { rawValue }

    var color: Color {
        switch self {
        case .active: return .green
        case .paused: return .orange
        case .cancelled: return .red
        case .trial: return .blue
        }
    }

    var iconName: String {
        switch self {
        case .active: return "checkmark.circle.fill"
        case .paused: return "pause.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        case .trial: return "clock.fill"
        }
    }
}
