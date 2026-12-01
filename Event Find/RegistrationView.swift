import SwiftUI

struct RegistrationView: View {
    var onSwitchToLogin: () -> Void = {}

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("Register")
                .font(.title.bold())
                .foregroundStyle(Color.authPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 12) {
                TextField("Full Name", text: $name)
                    .authFieldStyle()

                TextField("Email", text: $email)
                    .authEmailFieldBehavior()
                    .authFieldStyle()

                SecureField("Password", text: $password)
                    .authFieldStyle()

                SecureField("Confirm Password", text: $confirmPassword)
                    .authFieldStyle()
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.authPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button("Register", action: submit)
                .buttonStyle(AuthPrimaryButtonStyle())

            Button("Already have an account? Login", action: onSwitchToLogin)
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
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }
        errorMessage = nil
    }
}

#Preview {
    RegistrationView()
}
