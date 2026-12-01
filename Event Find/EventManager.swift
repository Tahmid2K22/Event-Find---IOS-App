import Combine
import FirebaseCore
import FirebaseFirestore
import Foundation

struct UpcomingEvent: Identifiable, Hashable {
    let id: String
    let title: String
    let month: String
    let day: String
    let time: String
    let location: String
    let category: String
    let price: String
    let description: String
    let eventDate: Date
    let createdBy: String

    init(
        id: String = UUID().uuidString,
        title: String,
        month: String,
        day: String,
        time: String,
        location: String,
        category: String,
        price: String,
        description: String,
        eventDate: Date = Date(),
        createdBy: String = ""
    ) {
        self.id = id
        self.title = title
        self.month = month
        self.day = day
        self.time = time
        self.location = location
        self.category = category
        self.price = price
        self.description = description
        self.eventDate = eventDate
        self.createdBy = createdBy
    }

    init?(document: QueryDocumentSnapshot) {
        let data = document.data()
        guard
            let title = data["title"] as? String,
            let location = data["location"] as? String,
            let category = data["category"] as? String
        else {
            return nil
        }

        let timestamp = data["eventDate"] as? Timestamp
        let date = timestamp?.dateValue() ?? Date()

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "d"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        self.id = document.documentID
        self.title = title
        self.eventDate = date
        self.month = (data["month"] as? String) ?? monthFormatter.string(from: date).uppercased()
        self.day = (data["day"] as? String) ?? dayFormatter.string(from: date)
        self.time = (data["time"] as? String) ?? timeFormatter.string(from: date)
        self.location = location
        self.category = category
        self.price = (data["price"] as? String) ?? "Free"
        self.description = (data["description"] as? String) ?? ""
        self.createdBy = (data["createdBy"] as? String) ?? ""
    }

    static let previewEvents: [UpcomingEvent] = [
        UpcomingEvent(
            id: "preview-1",
            title: "iOS Developer Meetup",
            month: "DEC",
            day: "12",
            time: "6:00 PM",
            location: "Downtown Tech Hub",
            category: "Tech",
            price: "Free",
            description: "Join local iOS engineers for lightning talks, SwiftUI demos, and networking."
        ),
        UpcomingEvent(
            id: "preview-2",
            title: "Winter Acoustic Night",
            month: "DEC",
            day: "15",
            time: "7:30 PM",
            location: "City Hall Auditorium",
            category: "Music",
            price: "$15",
            description: "An intimate evening featuring acoustic performances from regional indie artists."
        )
    ]
}

@MainActor
final class EventManager: ObservableObject {
    @Published var events: [UpcomingEvent] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var listener: ListenerRegistration?

    init(startListening: Bool = true) {
        if startListening {
            listenToEvents()
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
        events = []
        errorMessage = nil
    }

    func listenToEvents() {
        guard FirebaseApp.app() != nil else { return }
        listener?.remove()
        isLoading = true
        errorMessage = nil

        listener = Firestore.firestore()
            .collection("events")
            .order(by: "eventDate", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.isLoading = false
                    if let error {
                        self.errorMessage = error.localizedDescription
                        return
                    }
                    self.errorMessage = nil
                    let docs = snapshot?.documents ?? []
                    self.events = docs.compactMap { UpcomingEvent(document: $0) }
                }
            }
    }

    func addEvent(
        title: String,
        category: String,
        date: Date,
        location: String,
        price: String,
        description: String,
        userID: String
    ) async -> Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrice = price.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty, !trimmedLocation.isEmpty, !trimmedDescription.isEmpty else {
            errorMessage = "Please fill in title, location, and description."
            return false
        }

        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured."
            return false
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "d"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        let eventData: [String: Any] = [
            "title": trimmedTitle,
            "category": category,
            "eventDate": Timestamp(date: date),
            "month": monthFormatter.string(from: date).uppercased(),
            "day": dayFormatter.string(from: date),
            "time": timeFormatter.string(from: date),
            "location": trimmedLocation,
            "price": trimmedPrice.isEmpty ? "Free" : trimmedPrice,
            "description": trimmedDescription,
            "createdBy": userID,
            "createdAt": FieldValue.serverTimestamp()
        ]

        do {
            _ = try await Firestore.firestore().collection("events").addDocument(data: eventData)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
