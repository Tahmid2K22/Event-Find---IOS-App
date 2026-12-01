import SwiftUI

struct LoginView: View {
    var onSwitchToRegister: () -> Void = {}

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("Login")
                .font(.title.bold())
                .foregroundStyle(Color.authPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 12) {
                TextField("Email", text: $email)
                    .authEmailFieldBehavior()
                    .authFieldStyle()

                SecureField("Password", text: $password)
                    .authFieldStyle()
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.authPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button("Login", action: submit)
                .buttonStyle(AuthPrimaryButtonStyle())

            Button("Don't have an account? Register", action: onSwitchToRegister)
                .font(.footnote)
                .foregroundStyle(Color.authPrimary)
                .buttonStyle(.plain)
        }
        .frame(maxWidth: 380)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.authBackground.ignoresSafeArea())
    }

    private func submit() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }
        errorMessage = nil
    }
}

#Preview {
    LoginView()
}
