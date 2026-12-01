import SwiftUI

extension Color {
    static let authPrimary = Color(red: 0x35 / 255.0, green: 0x08 / 255.0, blue: 0x72 / 255.0)
    static let authBackground = Color(red: 0xE4 / 255.0, green: 0xEA / 255.0, blue: 0xF0 / 255.0)
}

extension View {
    func authFieldStyle() -> some View {
        self
            .textFieldStyle(.plain)
            .padding(12)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.authPrimary.opacity(0.3), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func authEmailFieldBehavior() -> some View {
        self
            .autocorrectionDisabled()
            #if os(iOS)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            #endif
    }
}

struct AuthPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundStyle(Color.authBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.authPrimary.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct AuthView: View {
    @State private var isLogin = true

    var body: some View {
        ZStack {
            Color.authBackground
                .ignoresSafeArea()

            if isLogin {
                LoginView(onSwitchToRegister: {
                    isLogin = false
                })
            } else {
                RegistrationView(onSwitchToLogin: {
                    isLogin = true
                })
            }
        }
    }
}

#Preview {
    AuthView()
}
