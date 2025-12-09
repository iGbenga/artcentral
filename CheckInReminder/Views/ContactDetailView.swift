//
//  ContactDetailView.swift
//  CheckInReminder
//
//  Detailed view of a contact with actions
//

import SwiftUI

struct ContactDetailView: View {
    @EnvironmentObject var contactStore: ContactStore
    @Environment(\.dismiss) var dismiss

    let contact: Contact

    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .center, spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text(contact.name)
                        .font(.title)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }

            Section("Contact Information") {
                if let birthday = contact.birthday {
                    HStack {
                        Label("Birthday", systemImage: "gift")
                        Spacer()
                        Text(birthday, style: .date)
                            .foregroundColor(.secondary)
                    }

                    if let days = contact.daysUntilBirthday {
                        HStack {
                            Text("Days until birthday")
                            Spacer()
                            Text("\(days) days")
                                .foregroundColor(days <= 7 ? .pink : .secondary)
                                .fontWeight(days <= 7 ? .semibold : .regular)
                        }
                    }
                }

                HStack {
                    Label("Check-in Frequency", systemImage: "calendar")
                    Spacer()
                    Text(contact.frequency.displayName)
                        .foregroundColor(.secondary)
                }

                if let lastContact = contact.lastContactDate {
                    HStack {
                        Label("Last Contact", systemImage: "clock")
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(lastContact, style: .date)
                            Text(lastContact, style: .relative)
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                } else {
                    HStack {
                        Label("Last Contact", systemImage: "clock")
                        Spacer()
                        Text("Never")
                            .foregroundColor(.secondary)
                    }
                }

                if let nextReminder = contact.nextReminderDate, contact.reminderEnabled {
                    HStack {
                        Label("Next Reminder", systemImage: "bell")
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(nextReminder, style: .date)
                            Text(nextReminder, style: .relative)
                                .font(.caption)
                        }
                        .foregroundColor(.orange)
                    }
                }

                HStack {
                    Label("Reminders", systemImage: "bell.badge")
                    Spacer()
                    Text(contact.reminderEnabled ? "Enabled" : "Disabled")
                        .foregroundColor(contact.reminderEnabled ? .green : .secondary)
                }
            }

            if !contact.notes.isEmpty {
                Section("Notes") {
                    Text(contact.notes)
                        .foregroundColor(.secondary)
                }
            }

            Section("Actions") {
                Button(action: { markAsContacted() }) {
                    Label("Mark as Contacted", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }

                Button(action: { openMessages() }) {
                    Label("Send Message", systemImage: "message.fill")
                }

                Button(action: { makeCall() }) {
                    Label("Call", systemImage: "phone.fill")
                }
            }

            Section {
                Button(action: { showingEditSheet = true }) {
                    Label("Edit Contact", systemImage: "pencil")
                }

                Button(role: .destructive, action: { showingDeleteAlert = true }) {
                    Label("Delete Contact", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Contact Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditContactView(contact: contact)
        }
        .alert("Delete Contact", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                contactStore.deleteContact(contact)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete \(contact.name)? This action cannot be undone.")
        }
    }

    private func markAsContacted() {
        contactStore.markAsContacted(contact)
    }

    private func openMessages() {
        // In a real app, this would open the Messages app
        // For now, it's a placeholder
        print("Opening messages for \(contact.name)")
    }

    private func makeCall() {
        // In a real app, this would initiate a call
        // For now, it's a placeholder
        print("Calling \(contact.name)")
    }
}

#Preview {
    NavigationView {
        ContactDetailView(contact: Contact(
            name: "John Doe",
            birthday: Date(),
            frequency: .weekly,
            lastContactDate: Date().addingTimeInterval(-86400 * 3),
            notes: "Great friend from college"
        ))
    }
    .environmentObject(ContactStore())
}
