import Foundation
import AuthenticationServices
import Supabase

@MainActor
final class AuthService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUserId: UUID?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let supabase = SupabaseManager.shared.client

    init() {
        Task { await checkSession() }
    }

    func checkSession() async {
        do {
            let session = try await supabase.auth.session
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            isAuthenticated = false
            currentUserId = nil
        }
    }

    func signInWithApple(idToken: String, nonce: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let session = try await supabase.auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: idToken,
                    nonce: nonce
                )
            )
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            errorMessage = "Innlogging med Apple feilet: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func signUpWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await supabase.auth.signUp(
                email: email,
                password: password
            )
            if let session = response.session {
                currentUserId = session.user.id
                isAuthenticated = true
            }
        } catch {
            errorMessage = "Registrering feilet: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func signInWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let session = try await supabase.auth.signIn(
                email: email,
                password: password
            )
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            errorMessage = "Innlogging feilet: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func signInWithMagicLink(email: String) async {
        isLoading = true
        errorMessage = nil
        do {
            try await supabase.auth.signInWithOTP(email: email)
            errorMessage = nil
        } catch {
            errorMessage = "Kunne ikke sende lenke: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func signOut() async {
        do {
            try await supabase.auth.signOut()
            isAuthenticated = false
            currentUserId = nil
        } catch {
            errorMessage = "Utlogging feilet: \(error.localizedDescription)"
        }
    }

    func deleteAccount() async {
        // Account deletion requires a server-side Edge Function with service role
        // For now, sign out locally
        await signOut()
    }
}
