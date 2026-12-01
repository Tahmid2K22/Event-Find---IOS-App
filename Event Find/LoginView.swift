import SwiftUI

struct LoginView: View {
    @ObservedObject var authManager: AuthManager
    var onSwitchToRegister: () -> Void = {}

    @State private var email = ""
    @State private var pass = ""

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 6) {
                Text("Event Find")
                    .font(.largeTitle.bold())
                    .foregroundStyle(violet)

                Text("Login")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.secondary)
            }

            VStack(spacing: 14) {
                TextField("Email", text: $email)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .overlay(
                        Capsule()
                            .stroke(violet.opacity(0.45), lineWidth: 1.2)
                    )
                    .clipShape(Capsule())

                SecureField("Password", text: $pass)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .overlay(
                        Capsule()
                            .stroke(violet.opacity(0.45), lineWidth: 1.2)
                    )
                    .clipShape(Capsule())
            }

            if let errorMessage = authManager.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 6)
            }

            VStack(spacing: 14) {
                Button(action: submit) {
                    Group {
                        if authManager.isLoading {
                            ProgressView()
                                .tint(Color.white)
                        } else {
                            Text("Login")
                                .fontWeight(.semibold)
                        }
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(violet)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(authManager.isLoading)

                Button("Don't have an account? Register", action: onSwitchToRegister)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(violet)
                    .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 360)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea())
    }

    private func submit() {
        Task {
            await authManager.signIn(email: email, password: pass)
        }
    }
}

#Preview {
    LoginView(authManager: AuthManager())
}
