import SwiftUI

struct NavBackButton: View {
    @Environment(\.dismiss) private var dismiss
    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    var body: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                Text("Back")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(violet)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(violet.opacity(0.1))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct HomeView: View {
    @ObservedObject var authManager: AuthManager
    @ObservedObject var eventManager: EventManager

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)
    private let categories = ["All", "Tech", "Music", "Workshop", "Art", "Networking"]

    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var eventToEdit: UpcomingEvent?

    private var filteredEvents: [UpcomingEvent] {
        eventManager.events.filter { event in
            let matchesCategory = selectedCategory == "All" || event.category == selectedCategory
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || event.title.localizedCaseInsensitiveContains(query)
                || event.location.localizedCaseInsensitiveContains(query)
                || event.category.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Event Find")
                                .font(.largeTitle.bold())
                                .foregroundStyle(violet)

                            Text("Discover events happening near you")
                                .font(.subheadline)
                                .foregroundStyle(Color.secondary)
                        }

                        Spacer()

                        HStack(spacing: 10) {
                            NavigationLink {
                                ProfileView(authManager: authManager, eventManager: eventManager)
                            } label: {
                                Image(systemName: "person.fill")
                                    .font(.headline)
                                    .foregroundStyle(violet)
                                    .padding(10)
                                    .background(violet.opacity(0.1))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Profile")

                            NavigationLink {
                                AddEventView(
                                    eventManager: eventManager,
                                    userID: authManager.currentUserID
                                )
                            } label: {
                                Image(systemName: "plus")
                                    .font(.headline)
                                    .foregroundStyle(Color.white)
                                    .padding(10)
                                    .background(violet)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Add Event")
                        }
                    }

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(violet)

                        TextField("Search events or locations", text: $searchText)
                            .textFieldStyle(.plain)

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .overlay(
                        Capsule()
                            .stroke(violet.opacity(0.35), lineWidth: 1.2)
                    )
                    .clipShape(Capsule())

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { category in
                                let isSelected = selectedCategory == category
                                Button {
                                    selectedCategory = category
                                } label: {
                                    Text(category)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(isSelected ? Color.white : violet)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(isSelected ? violet : violet.opacity(0.08))
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    HStack {
                        Text("Upcoming Events")
                            .font(.title3.bold())
                            .foregroundStyle(Color.primary)

                        Spacer()

                        Text("\(filteredEvents.count) events")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(violet)
                    }

                    if let errorMessage = eventManager.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(Color.red)
                    }

                    if eventManager.isLoading && eventManager.events.isEmpty {
                        ProgressView()
                            .tint(violet)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                    } else if filteredEvents.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.largeTitle)
                                .foregroundStyle(violet.opacity(0.7))

                            Text(eventManager.events.isEmpty ? "No upcoming events yet" : "No matching events")
                                .font(.headline)
                                .foregroundStyle(Color.primary)

                            Text(eventManager.events.isEmpty ? "Tap + to add the first event." : "Try a different search or category.")
                                .font(.subheadline)
                                .foregroundStyle(Color.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        LazyVStack(spacing: 14) {
                            ForEach(filteredEvents) { event in
                                let isCreator = !authManager.currentUserID.isEmpty && event.createdBy == authManager.currentUserID

                                NavigationLink(value: event) {
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(spacing: 6) {
                                            Text(event.category)
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(violet)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 4)
                                                .background(violet.opacity(0.1))
                                                .clipShape(Capsule())

                                            Spacer()

                                            Text(event.price)
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(Color.secondary)
                                        }

                                        HStack(alignment: .center, spacing: 12) {
                                            VStack(spacing: 2) {
                                                Text(event.month)
                                                    .font(.caption2.bold())
                                                    .foregroundStyle(violet)

                                                Text(event.day)
                                                    .font(.title2.bold())
                                                    .foregroundStyle(violet)
                                            }
                                            .frame(width: 54, height: 60)
                                            .background(violet.opacity(0.09))
                                            .clipShape(RoundedRectangle(cornerRadius: 12))

                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(event.title)
                                                    .font(.headline)
                                                    .foregroundStyle(Color.primary)
                                                    .multilineTextAlignment(.leading)

                                                VStack(alignment: .leading, spacing: 4) {
                                                    Label(event.time, systemImage: "clock")
                                                    Label(event.location, systemImage: "mappin.and.ellipse")
                                                    Label("\(event.goingCount) going", systemImage: "checkmark.circle")
                                                }
                                                .font(.subheadline)
                                                .foregroundStyle(Color.secondary)
                                            }

                                            Spacer(minLength: 0)

                                            if isCreator {
                                                Button {
                                                    eventToEdit = event
                                                } label: {
                                                    VStack(spacing: 4) {
                                                        Image(systemName: "pencil")
                                                            .font(.subheadline.weight(.semibold))
                                                        Text("Edit")
                                                            .font(.caption2.weight(.semibold))
                                                    }
                                                    .foregroundStyle(violet)
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 10)
                                                    .background(violet.opacity(0.1))
                                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                                }
                                                .buttonStyle(.borderless)
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(14)
                                    .background(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(violet.opacity(0.2), lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
            .background(Color.white.ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .navigationDestination(for: UpcomingEvent.self) { event in
                EventDetailView(
                    event: event,
                    authManager: authManager,
                    eventManager: eventManager
                )
            }
            .navigationDestination(item: $eventToEdit) { event in
                EditEventView(event: event, eventManager: eventManager)
            }
        }
        .tint(violet)
    }
}

#Preview {
    let previewManager = EventManager(startListening: false)
    previewManager.events = UpcomingEvent.previewEvents
    return HomeView(authManager: AuthManager(), eventManager: previewManager)
}
