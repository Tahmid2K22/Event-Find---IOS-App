import SwiftUI

struct EventFormFields: View {
    @Binding var title: String
    @Binding var category: String
    @Binding var eventDate: Date
    @Binding var location: String
    @Binding var price: String
    @Binding var description: String

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)
    private let categories = ["Tech", "Music", "Workshop", "Art", "Networking"]

    @State private var showDatePicker = false
    @State private var showTimePicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Event Title")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                TextField("Enter event title", text: $title)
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

            VStack(alignment: .leading, spacing: 8) {
                Text("Category")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { item in
                            let isSelected = category == item
                            Button {
                                category = item
                            } label: {
                                Text(item)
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
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Date & Time")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                HStack(spacing: 10) {
                    Button {
                        showDatePicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .foregroundStyle(violet)
                            Text(eventDate.formatted(date: .abbreviated, time: .omitted))
                                .foregroundStyle(Color.primary)
                        }
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .overlay(
                            Capsule()
                                .stroke(violet.opacity(0.45), lineWidth: 1.2)
                        )
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        showTimePicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "clock")
                                .foregroundStyle(violet)
                            Text(eventDate.formatted(date: .omitted, time: .shortened))
                                .foregroundStyle(Color.primary)
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 16)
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
            .sheet(isPresented: $showDatePicker) {
                VStack(spacing: 16) {
                    Text("Select Date")
                        .font(.headline)
                        .foregroundStyle(Color.primary)

                    DatePicker("", selection: $eventDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .tint(violet)

                    Button {
                        showDatePicker = false
                    } label: {
                        Text("Done")
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(violet)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Color.white.ignoresSafeArea())
                .presentationDetents([.height(500), .large])
                .presentationBackground(Color.white)
            }
            .sheet(isPresented: $showTimePicker) {
                VStack(spacing: 16) {
                    Text("Select Time")
                        .font(.headline)
                        .foregroundStyle(Color.primary)

                    DatePicker("", selection: $eventDate, displayedComponents: .hourAndMinute)
                        #if os(iOS)
                        .datePickerStyle(.wheel)
                        #endif
                        .labelsHidden()
                        .tint(violet)

                    Button {
                        showTimePicker = false
                    } label: {
                        Text("Done")
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(violet)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Color.white.ignoresSafeArea())
                .presentationDetents([.height(340)])
                .presentationBackground(Color.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Location")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                TextField("Venue or address", text: $location)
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
                Text("Price")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                TextField("Free or e.g. 500 TK", text: $price)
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
                Text("Description")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(violet)
                    .padding(.horizontal, 6)

                TextField("Describe your event", text: $description, axis: .vertical)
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
        }
    }
}

struct AddEventView: View {
    @ObservedObject var eventManager: EventManager
    let userID: String
    @Environment(\.dismiss) private var dismiss

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    @State private var title = ""
    @State private var category = "Tech"
    @State private var eventDate = Date().addingTimeInterval(86400)
    @State private var location = ""
    @State private var price = "Free"
    @State private var description = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                EventFormFields(
                    title: $title,
                    category: $category,
                    eventDate: $eventDate,
                    location: $location,
                    price: $price,
                    description: $description
                )

                if let errorMessage = eventManager.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(Color.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }

                Button(action: submit) {
                    Group {
                        if eventManager.isSaving {
                            ProgressView()
                                .tint(Color.white)
                        } else {
                            Text("Create Event")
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
                .disabled(eventManager.isSaving)
                .padding(.top, 8)
            }
            .padding(20)
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle("Add Event")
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
            eventManager.errorMessage = nil
        }
    }

    private func submit() {
        Task {
            let success = await eventManager.addEvent(
                title: title,
                category: category,
                date: eventDate,
                location: location,
                price: price,
                description: description,
                userID: userID
            )
            if success {
                dismiss()
            }
        }
    }
}

struct EditEventView: View {
    let event: UpcomingEvent
    @ObservedObject var eventManager: EventManager
    @Environment(\.dismiss) private var dismiss

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    @State private var title = ""
    @State private var category = "Tech"
    @State private var eventDate = Date()
    @State private var location = ""
    @State private var price = ""
    @State private var description = ""
    @State private var showDeleteConfirmation = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    EventFormFields(
                        title: $title,
                        category: $category,
                        eventDate: $eventDate,
                        location: $location,
                        price: $price,
                        description: $description
                    )

                    if let errorMessage = eventManager.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(Color.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 6)
                    }

                    VStack(spacing: 12) {
                        Button(action: save) {
                            Group {
                                if eventManager.isSaving {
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
                        .disabled(eventManager.isSaving)

                        Button {
                            showDeleteConfirmation = true
                        } label: {
                            Text("Delete Event")
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .overlay(
                                    Capsule()
                                        .stroke(Color.red.opacity(0.45), lineWidth: 1.2)
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(eventManager.isSaving)
                    }
                    .padding(.top, 8)
                }
                .padding(20)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
            .background(Color.white.ignoresSafeArea())

            if showDeleteConfirmation {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if !eventManager.isSaving {
                            showDeleteConfirmation = false
                        }
                    }

                VStack(spacing: 16) {
                    Text("Delete Event?")
                        .font(.headline)
                        .foregroundStyle(Color.primary)

                    Text("This will permanently remove \"\(event.title)\".")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12) {
                        Button {
                            showDeleteConfirmation = false
                        } label: {
                            Text("Cancel")
                                .fontWeight(.semibold)
                                .foregroundStyle(violet)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .overlay(
                                    Capsule()
                                        .stroke(violet.opacity(0.45), lineWidth: 1.2)
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(eventManager.isSaving)

                        Button {
                            Task {
                                let deleted = await eventManager.deleteEvent(eventID: event.id)
                                if deleted {
                                    showDeleteConfirmation = false
                                    dismiss()
                                }
                            }
                        } label: {
                            Group {
                                if eventManager.isSaving {
                                    ProgressView()
                                        .tint(Color.white)
                                } else {
                                    Text("Delete")
                                        .fontWeight(.semibold)
                                }
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.red)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(eventManager.isSaving)
                    }
                }
                .padding(24)
                .frame(maxWidth: 320)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 10)
                .padding(24)
            }
        }
        .navigationTitle("Edit Event")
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
            eventManager.errorMessage = nil
            title = event.title
            category = event.category
            eventDate = event.eventDate
            location = event.location
            price = event.price
            description = event.description
        }
    }

    private func save() {
        Task {
            let success = await eventManager.updateEvent(
                eventID: event.id,
                title: title,
                category: category,
                date: eventDate,
                location: location,
                price: price,
                description: description
            )
            if success {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddEventView(eventManager: EventManager(startListening: false), userID: "preview-user")
    }
}
