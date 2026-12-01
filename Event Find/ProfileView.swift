import SwiftUI

struct ProfileView: View {
    @ObservedObject var authManager: AuthManager

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    private var initials: String {
        let source = authManager.profile.name.isEmpty ? authManager.profile.email : authManager.profile.name
        let parts = source.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map { String($0).uppercased() }.joined()
        return letters.isEmpty ? "U" : letters
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        Text(initials)
                            .font(.title.bold())
                            .foregroundStyle(violet)
                            .frame(width: 84, height: 84)
                            .background(violet.opacity(0.12))
                            .clipShape(Circle())

                        Text(authManager.profile.name.isEmpty ? "User" : authManager.profile.name)
                            .font(.title2.bold())
                            .foregroundStyle(Color.primary)

                        Text(authManager.profile.email)
                            .font(.subheadline)
                            .foregroundStyle(Color.secondary)
                    }
                    .padding(.top, 8)

                    HStack(spacing: 12) {
                        VStack(spacing: 4) {
                            Text("\(authManager.profile.savedEventIDs.count)")
                                .font(.title3.bold())
                                .foregroundStyle(violet)
                            Text("Saved")
                                .font(.caption)
                                .foregroundStyle(Color.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(violet.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                        VStack(spacing: 4) {
                            Text("\(authManager.profile.joinedEventIDs.count)")
                                .font(.title3.bold())
                                .foregroundStyle(violet)
                            Text("Joined")
                                .font(.caption)
                                .foregroundStyle(Color.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(violet.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bio")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(violet)
                            Text(authManager.profile.bio.isEmpty ? "No bio added yet." : authManager.profile.bio)
                                .font(.subheadline)
                                .foregroundStyle(authManager.profile.bio.isEmpty ? Color.secondary : Color.primary)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 4) {
                            Text("City")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(violet)
                            Text(authManager.profile.city.isEmpty ? "Not set" : authManager.profile.city)
                                .font(.subheadline)
                                .foregroundStyle(authManager.profile.city.isEmpty ? Color.secondary : Color.primary)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Phone")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(violet)
                            Text(authManager.profile.phone.isEmpty ? "Not set" : authManager.profile.phone)
                                .font(.subheadline)
                                .foregroundStyle(authManager.profile.phone.isEmpty ? Color.secondary : Color.primary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(violet.opacity(0.2), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if let profileError = authManager.profileErrorMessage {
                        Text(profileError)
                            .font(.footnote)
                            .foregroundStyle(Color.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    VStack(spacing: 12) {
                        NavigationLink {
                            EditProfileView(authManager: authManager)
                        } label: {
                            Text("Edit Profile")
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(violet)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        Button {
                            authManager.signOut()
                        } label: {
                            Text("Logout")
                                .fontWeight(.semibold)
                                .foregroundStyle(violet)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .overlay(
                                    Capsule()
                                        .stroke(violet.opacity(0.45), lineWidth: 1.2)
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
            .background(Color.white.ignoresSafeArea())
            .navigationTitle("Profile")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .task {
                await authManager.loadProfile()
            }
        }
        .tint(violet)
    }
}

struct EditProfileView: View {
    @ObservedObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var bio = ""
    @State private var city = ""
    @State private var phone = ""

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Full Name")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 6)

                    TextField("Full Name", text: $name)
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

                VStack(alignment: .leading, spacing: 6) {
                    Text("City")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 6)

                    TextField("City", text: $city)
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

                VStack(alignment: .leading, spacing: 6) {
                    Text("Phone")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 6)

                    TextField("Phone", text: $phone)
                        .textFieldStyle(.plain)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .overlay(
                            Capsule()
                                .stroke(violet.opacity(0.45), lineWidth: 1.2)
                        )
                        .clipShape(Capsule())
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Bio")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 6)

                    TextField("Tell people about yourself", text: $bio, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...6)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(violet.opacity(0.45), lineWidth: 1.2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                if let errorMessage = authManager.profileErrorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(Color.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }

                Button(action: save) {
                    Group {
                        if authManager.isProfileLoading {
                            ProgressView()
                                .tint(Color.white)
                        } else {
                            Text("Save Changes")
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
                .disabled(authManager.isProfileLoading)
                .padding(.top, 8)
            }
            .padding(20)
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle("Edit Profile")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            authManager.profileErrorMessage = nil
            name = authManager.profile.name
            bio = authManager.profile.bio
            city = authManager.profile.city
            phone = authManager.profile.phone
        }
    }

    private func save() {
        Task {
            let success = await authManager.updateProfile(
                name: name,
                bio: bio,
                city: city,
                phone: phone
            )
            if success {
                dismiss()
            }
        }
    }
}

#Preview {
    ProfileView(authManager: AuthManager())
}
