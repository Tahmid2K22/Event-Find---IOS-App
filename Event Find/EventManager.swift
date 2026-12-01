import Combine
import FirebaseCore
import FirebaseFirestore
import Foundation

enum FirestoreJSON {
    static func decode<T: Decodable>(_ type: T.Type, from data: [String: Any], documentID: String? = nil) -> T? {
        var raw = data
        if let documentID {
            raw["id"] = documentID
        }
        let sanitized = sanitizeDictionary(raw)
        guard
            JSONSerialization.isValidJSONObject(sanitized),
            let jsonData = try? JSONSerialization.data(withJSONObject: sanitized)
        else {
            return nil
        }
        return try? JSONDecoder().decode(T.self, from: jsonData)
    }

    private static func sanitizeDictionary(_ dict: [String: Any]) -> [String: Any] {
        var result: [String: Any] = [:]
        for (key, value) in dict {
            if let sanitizedValue = sanitizeValue(value) {
                result[key] = sanitizedValue
            }
        }
        return result
    }

    private static func sanitizeValue(_ value: Any) -> Any? {
        switch value {
        case let timestamp as Timestamp:
            return timestamp.dateValue().timeIntervalSince1970
        case let date as Date:
            return date.timeIntervalSince1970
        case let reference as DocumentReference:
            return reference.path
        case let geoPoint as GeoPoint:
            return ["latitude": geoPoint.latitude, "longitude": geoPoint.longitude]
        case let array as [Any]:
            return array.compactMap { sanitizeValue($0) }
        case let dict as [String: Any]:
            return sanitizeDictionary(dict)
        case is String, is NSNumber, is NSNull:
            return value
        default:
            return nil
        }
    }
}

struct UpcomingEvent: Identifiable, Hashable, Decodable {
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
    let goingCount: Int

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case month
        case day
        case time
        case location
        case category
        case price
        case description
        case eventDate
        case createdBy
        case goingCount
    }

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
        createdBy: String = "",
        goingCount: Int = 0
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
        self.goingCount = max(0, goingCount)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.title = try container.decode(String.self, forKey: .title)
        self.location = try container.decode(String.self, forKey: .location)
        self.category = try container.decode(String.self, forKey: .category)

        let timestamp = try container.decodeIfPresent(Double.self, forKey: .eventDate)
        let date = timestamp.map { Date(timeIntervalSince1970: $0) } ?? Date()
        self.eventDate = date

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "d"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        self.month = try container.decodeIfPresent(String.self, forKey: .month)
            ?? monthFormatter.string(from: date).uppercased()
        self.day = try container.decodeIfPresent(String.self, forKey: .day)
            ?? dayFormatter.string(from: date)
        self.time = try container.decodeIfPresent(String.self, forKey: .time)
            ?? timeFormatter.string(from: date)

        let rawPrice = try container.decodeIfPresent(String.self, forKey: .price) ?? "Free"
        self.price = UpcomingEvent.formatPrice(rawPrice)
        self.description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.createdBy = try container.decodeIfPresent(String.self, forKey: .createdBy) ?? ""
        self.goingCount = max(0, try container.decodeIfPresent(Int.self, forKey: .goingCount) ?? 0)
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
            description: "Join local iOS engineers for lightning talks, SwiftUI demos, and networking.",
            goingCount: 25
        ),
        UpcomingEvent(
            id: "preview-2",
            title: "Winter Acoustic Night",
            month: "DEC",
            day: "15",
            time: "7:30 PM",
            location: "City Hall Auditorium",
            category: "Music",
            price: "15 TK",
            description: "An intimate evening featuring acoustic performances from regional indie artists.",
            goingCount: 18
        )
    ]

    static func formatPrice(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.caseInsensitiveCompare("free") == .orderedSame {
            return "Free"
        }

        var cleaned = trimmed.replacingOccurrences(of: "$", with: "")
        cleaned = cleaned.replacingOccurrences(
            of: #"(?i)\btk\b"#,
            with: "",
            options: .regularExpression
        )
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Free" : "\(cleaned) TK"
    }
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
                    self.events = docs
                        .compactMap { FirestoreJSON.decode(UpcomingEvent.self, from: $0.data(), documentID: $0.documentID) }
                        .sorted {
                            if $0.goingCount != $1.goingCount {
                                return $0.goingCount > $1.goingCount
                            }
                            return $0.eventDate < $1.eventDate
                        }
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
        guard var eventData = validatedEventData(
            title: title,
            category: category,
            date: date,
            location: location,
            price: price,
            description: description
        ) else {
            return false
        }

        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured."
            return false
        }

        eventData["createdBy"] = userID
        eventData["goingCount"] = 0
        eventData["createdAt"] = FieldValue.serverTimestamp()

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            _ = try await Firestore.firestore().collection("events").addDocument(data: eventData)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func updateEvent(
        eventID: String,
        title: String,
        category: String,
        date: Date,
        location: String,
        price: String,
        description: String
    ) async -> Bool {
        guard var eventData = validatedEventData(
            title: title,
            category: category,
            date: date,
            location: location,
            price: price,
            description: description
        ) else {
            return false
        }

        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured."
            return false
        }

        eventData["updatedAt"] = FieldValue.serverTimestamp()

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            try await Firestore.firestore()
                .collection("events")
                .document(eventID)
                .setData(eventData, merge: true)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteEvent(eventID: String) async -> Bool {
        guard FirebaseApp.app() != nil else {
            errorMessage = "Firebase is not configured."
            return false
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            try await Firestore.firestore()
                .collection("events")
                .document(eventID)
                .delete()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func validatedEventData(
        title: String,
        category: String,
        date: Date,
        location: String,
        price: String,
        description: String
    ) -> [String: Any]? {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
        let formattedPrice = UpcomingEvent.formatPrice(price)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty, !trimmedLocation.isEmpty, !trimmedDescription.isEmpty else {
            errorMessage = "Please fill in title, location, and description."
            return nil
        }

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "d"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        return [
            "title": trimmedTitle,
            "category": category,
            "eventDate": Timestamp(date: date),
            "month": monthFormatter.string(from: date).uppercased(),
            "day": dayFormatter.string(from: date),
            "time": timeFormatter.string(from: date),
            "location": trimmedLocation,
            "price": formattedPrice,
            "description": trimmedDescription
        ]
    }
}
