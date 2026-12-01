import SwiftUI

struct EventDetailView: View {
    let event: UpcomingEvent
    let isSaved: Bool
    let isJoined: Bool
    var onToggleSave: () -> Void = {}
    var onToggleJoin: () -> Void = {}

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(event.category)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(violet)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(violet.opacity(0.1))
                        .clipShape(Capsule())

                    Spacer()

                    Text(event.price)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(violet)
                }

                Text(event.title)
                    .font(.title.bold())
                    .foregroundStyle(Color.primary)

                VStack(alignment: .leading, spacing: 12) {
                    Label("\(event.month) \(event.day)", systemImage: "calendar")
                    Label(event.time, systemImage: "clock")
                    Label(event.location, systemImage: "mappin.and.ellipse")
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

                    Text(event.description)
                        .font(.body)
                        .foregroundStyle(Color.secondary)
                }

                Button(action: onToggleJoin) {
                    Text(isJoined ? "Registered" : "Join Event")
                        .fontWeight(.semibold)
                        .foregroundStyle(isJoined ? violet : Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(isJoined ? violet.opacity(0.12) : violet)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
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
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: onToggleSave) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(violet)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        EventDetailView(
            event: UpcomingEvent.previewEvents[0],
            isSaved: false,
            isJoined: false
        )
    }
}
