import Combine
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import Foundation

struct UserProfile {
    var name: String = ""
    var email: String = ""
    var bio: String = ""
    var city: String = ""
    var phone: String = ""
    var savedEventIDs: Set<String> = []
    var joinedEventIDs: Set<String> = []
}

@MainActor
final class AuthManager: ObservableObject {
    @Published var user: User?
    @Published var profile = UserProfile()
    @Published var isLoading = false
    @Published var isProfileLoading = false
    @Published var errorMessage: String?
    @Published var profileErrorMessage: String?

    var isAuthenticated: Bool {
        user != nil
    }

    var currentUserID: String {
        user?.uid ?? ""
    }

    init() {
        guard FirebaseApp.app() != nil else { return }
        let currentUser = Auth.auth().currentUser
        user = currentUser
        if let currentUser {
            Task { await loadProfile(for: currentUser) }
        }

        _ = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.user = user
                if let user {
                    await self.loadProfile(for: user)
                } else {
                    self.profile = UserProfile()
                }
            }
        }
    }

    func clearError() {
        errorMessage = nil
    }

    func signIn(email: String, password: String) async {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }

        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured. Add GoogleService-Info.plist to the project."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await Auth.auth().signIn(withEmail: trimmedEmail, password: password)
            user = result.user
            await loadProfile(for: result.user)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func register(name: String, email: String, password: String, confirmPassword: String) async {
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

        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured. Add GoogleService-Info.plist to the project."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await Auth.auth().createUser(withEmail: trimmedEmail, password: password)
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = trimmedName
            try await changeRequest.commitChanges()

            let initialProfile: [String: Any] = [
                "name": trimmedName,
                "email": trimmedEmail,
                "bio": "",
                "city": "",
                "phone": "",
                "savedEventIds": [],
                "joinedEventIds": [],
                "createdAt": FieldValue.serverTimestamp()
            ]
            try await Firestore.firestore()
                .collection("users")
                .document(result.user.uid)
                .setData(initialProfile, merge: true)

            user = Auth.auth().currentUser ?? result.user
            profile = UserProfile(name: trimmedName, email: trimmedEmail)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadProfile(for currentUser: User? = nil) async {
        guard let targetUser = currentUser ?? user ?? Auth.auth().currentUser else { return }
        guard FirebaseApp.app() != nil else { return }

        isProfileLoading = true
        profileErrorMessage = nil
        defer { isProfileLoading = false }

        let fallbackName = targetUser.displayName ?? ""
        let fallbackEmail = targetUser.email ?? ""
        let docRef = Firestore.firestore().collection("users").document(targetUser.uid)

        do {
            let snapshot = try await docRef.getDocument()
            if let data = snapshot.data() {
                let savedIDs = data["savedEventIds"] as? [String] ?? []
                let joinedIDs = data["joinedEventIds"] as? [String] ?? []
                profile = UserProfile(
                    name: (data["name"] as? String) ?? fallbackName,
                    email: (data["email"] as? String) ?? fallbackEmail,
                    bio: (data["bio"] as? String) ?? "",
                    city: (data["city"] as? String) ?? "",
                    phone: (data["phone"] as? String) ?? "",
                    savedEventIDs: Set(savedIDs),
                    joinedEventIDs: Set(joinedIDs)
                )
            } else {
                let initialData: [String: Any] = [
                    "name": fallbackName,
                    "email": fallbackEmail,
                    "bio": "",
                    "city": "",
                    "phone": "",
                    "savedEventIds": [],
                    "joinedEventIds": [],
                    "createdAt": FieldValue.serverTimestamp()
                ]
                try await docRef.setData(initialData, merge: true)
                profile = UserProfile(name: fallbackName, email: fallbackEmail)
            }
        } catch {
            profile = UserProfile(name: fallbackName, email: fallbackEmail)
            profileErrorMessage = error.localizedDescription
        }
    }

    func updateProfile(name: String, bio: String, city: String, phone: String) async -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBio = bio.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            profileErrorMessage = "Full name cannot be empty."
            return false
        }

        guard FirebaseApp.app() != nil, let currentUser = user ?? Auth.auth().currentUser else {
            profileErrorMessage = "Please sign in to update your profile."
            return false
        }

        isProfileLoading = true
        profileErrorMessage = nil
        defer { isProfileLoading = false }

        do {
            if currentUser.displayName != trimmedName {
                let changeRequest = currentUser.createProfileChangeRequest()
                changeRequest.displayName = trimmedName
                try await changeRequest.commitChanges()
            }

            let emailValue = currentUser.email ?? profile.email
            let updates: [String: Any] = [
                "name": trimmedName,
                "email": emailValue,
                "bio": trimmedBio,
                "city": trimmedCity,
                "phone": trimmedPhone,
                "updatedAt": FieldValue.serverTimestamp()
            ]

            try await Firestore.firestore()
                .collection("users")
                .document(currentUser.uid)
                .setData(updates, merge: true)

            profile.name = trimmedName
            profile.email = emailValue
            profile.bio = trimmedBio
            profile.city = trimmedCity
            profile.phone = trimmedPhone
            return true
        } catch {
            profileErrorMessage = error.localizedDescription
            return false
        }
    }

    func toggleSavedEvent(_ eventID: String) {
        let isCurrentlySaved = profile.savedEventIDs.contains(eventID)
        if isCurrentlySaved {
            profile.savedEventIDs.remove(eventID)
        } else {
            profile.savedEventIDs.insert(eventID)
        }
        updateUserEventSet(field: "savedEventIds", eventID: eventID, add: !isCurrentlySaved)
    }

    func toggleJoinedEvent(_ eventID: String) {
        let isCurrentlyJoined = profile.joinedEventIDs.contains(eventID)
        if isCurrentlyJoined {
            profile.joinedEventIDs.remove(eventID)
        } else {
            profile.joinedEventIDs.insert(eventID)
        }
        updateUserEventSet(field: "joinedEventIds", eventID: eventID, add: !isCurrentlyJoined)
    }

    private func updateUserEventSet(field: String, eventID: String, add: Bool) {
        guard FirebaseApp.app() != nil, let uid = (user ?? Auth.auth().currentUser)?.uid else { return }
        let update: [String: Any] = [
            field: add ? FieldValue.arrayUnion([eventID]) : FieldValue.arrayRemove([eventID])
        ]
        Task {
            try? await Firestore.firestore()
                .collection("users")
                .document(uid)
                .setData(update, merge: true)
        }
    }

    func signOut() {
        errorMessage = nil
        profileErrorMessage = nil
        if FirebaseApp.app() != nil {
            do {
                try Auth.auth().signOut()
            } catch {
                errorMessage = error.localizedDescription
                return
            }
        }
        user = nil
        profile = UserProfile()
    }
}
