import Combine
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import Foundation

struct UserProfile: Decodable {
    var name: String = ""
    var email: String = ""
    var goingEventIDs: Set<String> = []

    enum CodingKeys: String, CodingKey {
        case name
        case email
        case goingEventIds
        case joinedEventIds
    }

    init(name: String = "", email: String = "", goingEventIDs: Set<String> = []) {
        self.name = name
        self.email = email
        self.goingEventIDs = goingEventIDs
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.email = try container.decodeIfPresent(String.self, forKey: .email) ?? ""

        let going = try container.decodeIfPresent([String].self, forKey: .goingEventIds)
        let joined = try container.decodeIfPresent([String].self, forKey: .joinedEventIds)
        self.goingEventIDs = Set(going ?? joined ?? [])
    }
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
                "goingEventIds": [],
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
            if let data = snapshot.data(),
               var decoded = FirestoreJSON.decode(UserProfile.self, from: data) {
                if decoded.name.isEmpty {
                    decoded.name = fallbackName
                }
                if decoded.email.isEmpty {
                    decoded.email = fallbackEmail
                }
                profile = decoded
            } else {
                let initialData: [String: Any] = [
                    "name": fallbackName,
                    "email": fallbackEmail,
                    "goingEventIds": [],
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

    func updateProfile(name: String) async -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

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
                "updatedAt": FieldValue.serverTimestamp()
            ]

            try await Firestore.firestore()
                .collection("users")
                .document(currentUser.uid)
                .setData(updates, merge: true)

            profile.name = trimmedName
            profile.email = emailValue
            return true
        } catch {
            profileErrorMessage = error.localizedDescription
            return false
        }
    }

    func toggleGoingEvent(_ eventID: String) {
        let isCurrentlyGoing = profile.goingEventIDs.contains(eventID)
        if isCurrentlyGoing {
            profile.goingEventIDs.remove(eventID)
        } else {
            profile.goingEventIDs.insert(eventID)
        }

        guard FirebaseApp.app() != nil, let uid = (user ?? Auth.auth().currentUser)?.uid else { return }
        let userUpdate: [String: Any] = [
            "goingEventIds": isCurrentlyGoing ? FieldValue.arrayRemove([eventID]) : FieldValue.arrayUnion([eventID])
        ]
        let delta = Int64(isCurrentlyGoing ? -1 : 1)

        Task {
            let db = Firestore.firestore()
            try? await db.collection("users").document(uid).setData(userUpdate, merge: true)
            try? await db.collection("events").document(eventID).setData(
                ["goingCount": FieldValue.increment(delta)],
                merge: true
            )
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
