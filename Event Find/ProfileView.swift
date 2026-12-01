import SwiftUI

struct ProfileView: View {
    @ObservedObject var authManager: AuthManager
    @ObservedObject var eventManager: EventManager

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    private var initials: String {
        let source = authManager.profile.name.isEmpty ? authManager.profile.email : authManager.profile.name
        let parts = source.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map { String($0).uppercased() }.joined()
        return letters.isEmpty ? "U" : letters
    }

    private var myEvents: [UpcomingEvent] {
        let uid = authManager.currentUserID
        guard !uid.isEmpty else { return [] }
        return eventManager.events.filter { $0.createdBy == uid }
    }

    var body: some View {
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
                        Text("\(authManager.profile.goingEventIDs.count)")
                            .font(.title3.bold())
                            .foregroundStyle(violet)
                        Text("Going")
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(violet.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    VStack(spacing: 4) {
                        Text("\(myEvents.count)")
                            .font(.title3.bold())
                            .foregroundStyle(violet)
                        Text("Created")
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(violet.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                if let profileError = authManager.profileErrorMessage {
                    Text(profileError)
                        .font(.footnote)
                        .foregroundStyle(Color.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("My Events")
                            .font(.headline)
                            .foregroundStyle(Color.primary)

                        Spacer()

                        NavigationLink {
                            AddEventView(
                                eventManager: eventManager,
                                userID: authManager.currentUserID
                            )
                        } label: {
                            Label("Add", systemImage: "plus")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(violet)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(violet.opacity(0.1))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }

                    if myEvents.isEmpty {
                        Text("You haven't created any events yet.")
                            .font(.subheadline)
                            .foregroundStyle(Color.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(violet.opacity(0.04))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    } else {
                        ForEach(myEvents) { event in
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(event.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Color.primary)

                                    Text("\(event.month) \(event.day) • \(event.time) • \(event.location)")
                                        .font(.caption)
                                        .foregroundStyle(Color.secondary)
                                }

                                Spacer()

                                NavigationLink {
                                    EditEventView(event: event, eventManager: eventManager)
                                } label: {
                                    Text("Edit")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(violet)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(violet.opacity(0.2), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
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
        .navigationBarBackButtonHidden(true)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavBackButton()
            }
        }
        #endif
        .task {
            await authManager.loadProfile()
        }
    }
}

struct EditProfileView: View {
    @ObservedObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""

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
        .navigationBarBackButtonHidden(true)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavBackButton()
            }
        }
        #endif
        .onAppear {
            authManager.profileErrorMessage = nil
            name = authManager.profile.name
        }
    }

    private func save() {
        Task {
            let success = await authManager.updateProfile(name: name)
            if success {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView(authManager: AuthManager(), eventManager: EventManager(startListening: false))
    }
}
