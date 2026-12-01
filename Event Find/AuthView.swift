import SwiftUI

struct AuthView: View {
    @ObservedObject var authManager: AuthManager
    @State private var isLogin = true

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            if isLogin {
                LoginView(
                    authManager: authManager,
                    onSwitchToRegister: {
                        authManager.clearError()
                        isLogin = false
                    }
                )
            } else {
                RegistrationView(
                    authManager: authManager,
                    onSwitchToLogin: {
                        authManager.clearError()
                        isLogin = true
                    }
                )
            }
        }
    }
}

#Preview {
    AuthView(authManager: AuthManager())
}
