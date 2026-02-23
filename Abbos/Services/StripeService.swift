import Foundation
import Supabase

final class StripeService {
    static let shared = StripeService()

    private let supabase = SupabaseManager.shared.client

    static let monthlyPriceId = "price_MONTHLY_ID"
    static let yearlyPriceId = "price_YEARLY_ID"

    func createCheckoutURL(priceId: String) async throws -> URL {
        struct CheckoutRequest: Encodable {
            let price_id: String
        }

        struct CheckoutResponse: Decodable {
            let url: String
        }

        let response: CheckoutResponse = try await supabase.functions
            .invoke(
                "create-checkout",
                options: .init(body: CheckoutRequest(price_id: priceId))
            )

        guard let url = URL(string: response.url) else {
            throw StripeError.invalidURL
        }
        return url
    }

    func createPortalURL() async throws -> URL {
        struct PortalResponse: Decodable {
            let url: String
        }

        let response: PortalResponse = try await supabase.functions
            .invoke("create-portal-session")

        guard let url = URL(string: response.url) else {
            throw StripeError.invalidURL
        }
        return url
    }
}

enum StripeError: LocalizedError {
    case invalidURL
    case checkoutFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Ugyldig betalingslenke"
        case .checkoutFailed: return "Betaling feilet"
        }
    }
}
