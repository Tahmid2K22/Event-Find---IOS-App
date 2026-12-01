import SwiftUI

struct EventDetailView: View {
    let event: UpcomingEvent
    @ObservedObject var authManager: AuthManager
    @ObservedObject var eventManager: EventManager
    @Environment(\.dismiss) private var dismiss

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    private var liveEvent: UpcomingEvent {
        eventManager.events.first(where: { $0.id == event.id }) ?? event
    }

    private var isGoing: Bool {
        authManager.profile.goingEventIDs.contains(liveEvent.id)
    }

    private var isCreator: Bool {
        let uid = authManager.currentUserID
        return !uid.isEmpty && liveEvent.createdBy == uid
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(liveEvent.category)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(violet.opacity(0.1))
                        .clipShape(Capsule())

                    Spacer()

                    Text(liveEvent.price)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(violet)
                }

                Text(liveEvent.title)
                    .font(.title.bold())
                    .foregroundStyle(Color.primary)

                VStack(alignment: .leading, spacing: 12) {
                    Label("\(liveEvent.month) \(liveEvent.day)", systemImage: "calendar")
                    Label(liveEvent.time, systemImage: "clock")
                    Label(liveEvent.location, systemImage: "mappin.and.ellipse")
                    Label("\(liveEvent.goingCount) going", systemImage: "checkmark.circle")
                }
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(violet.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(violet.opacity(0.2), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 8) {
                    Text("About Event")
                        .font(.headline)
                        .foregroundStyle(Color.primary)

                    Text(liveEvent.description)
                        .font(.body)
                        .foregroundStyle(Color.secondary)
                }

                VStack(spacing: 12) {
                    Button {
                        authManager.toggleGoingEvent(liveEvent.id)
                    } label: {
                        Label("Going", systemImage: isGoing ? "checkmark.circle.fill" : "checkmark.circle")
                            .fontWeight(.semibold)
                            .foregroundStyle(isGoing ? violet : Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(isGoing ? violet.opacity(0.12) : violet)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    if isCreator {
                        NavigationLink {
                            EditEventView(event: liveEvent, eventManager: eventManager)
                        } label: {
                            Text("Edit Event")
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
                .padding(.top, 8)
            }
            .padding(20)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle("Event Details")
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
        .onChange(of: eventManager.events) { _, newEvents in
            if !newEvents.contains(where: { $0.id == event.id }) {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        EventDetailView(
            event: UpcomingEvent.previewEvents[0],
            authManager: AuthManager(),
            eventManager: EventManager(startListening: false)
        )
    }
}
