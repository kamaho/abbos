import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: AuthViewModel

    init(authService: AuthService) {
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: authService))
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "creditcard.and.123")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("Logg inn på Abbos")
                .font(.title.bold())

            Text("Hold oversikt over alle dine abonnementer")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
                request.nonce = viewModel.generateNonce()
            } onCompletion: { result in
                viewModel.handleAppleSignIn(result: result)
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 52)
            .cornerRadius(12)

            Button {
                viewModel.showEmailLogin.toggle()
            } label: {
                HStack {
                    Image(systemName: "envelope")
                    Text("Logg inn med e-post")
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color(.systemGray5))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            if let error = authService.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(24)
        .sheet(isPresented: $viewModel.showEmailLogin) {
            EmailLoginSheet(viewModel: viewModel)
        }
    }
}

struct EmailLoginSheet: View {
    @ObservedObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Picker("", selection: $viewModel.isSignUp) {
                    Text("Logg inn").tag(false)
                    Text("Registrer").tag(true)
                }
                .pickerStyle(.segmented)

                TextField("E-post", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .textFieldStyle(.roundedBorder)

                SecureField("Passord", text: $viewModel.password)
                    .textContentType(viewModel.isSignUp ? .newPassword : .password)
                    .textFieldStyle(.roundedBorder)

                Button {
                    viewModel.handleEmailAction()
                    dismiss()
                } label: {
                    Text(viewModel.isSignUp ? "Registrer" : "Logg inn")
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                }

                Button("Send innloggingslenke") {
                    viewModel.handleMagicLink()
                    dismiss()
                }
                .font(.subheadline)
                .foregroundStyle(.blue)

                if viewModel.authService.isLoading {
                    ProgressView()
                }
            }
            .padding(24)
            .navigationTitle(viewModel.isSignUp ? "Registrer" : "Logg inn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
