import Foundation
import AuthenticationServices
import CryptoKit

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var showEmailLogin = false
    @Published var isSignUp = false

    let authService: AuthService
    private var currentNonce: String?

    init(authService: AuthService) {
        self.authService = authService
    }

    func handleAppleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityTokenData = credential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8),
                  let nonce = currentNonce else {
                authService.errorMessage = "Kunne ikke hente Apple-legitimasjon"
                return
            }

            Task {
                await authService.signInWithApple(idToken: identityToken, nonce: nonce)
            }

        case .failure(let error):
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                authService.errorMessage = "Apple-innlogging avbrutt"
            }
        }
    }

    func generateNonce() -> String {
        let nonce = randomNonceString()
        currentNonce = nonce
        return sha256(nonce)
    }

    func handleEmailAction() {
        Task {
            if isSignUp {
                await authService.signUpWithEmail(email: email, password: password)
            } else {
                await authService.signInWithEmail(email: email, password: password)
            }
        }
    }

    func handleMagicLink() {
        Task {
            await authService.signInWithMagicLink(email: email)
        }
    }

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        _ = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }

    private func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hashed = SHA256.hash(data: data)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
}
