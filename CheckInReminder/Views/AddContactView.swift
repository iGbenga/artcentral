//
//  AddContactView.swift
//  CheckInReminder
//
//  Form for adding or editing a contact
//

import SwiftUI

struct AddContactView: View {
    @EnvironmentObject var contactStore: ContactStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var birthday: Date = Date()
    @State private var hasBirthday = false
    @State private var frequency: ContactFrequency = .weekly
    @State private var customDays = 7
    @State private var notes = ""
    @State private var reminderEnabled = true

    var body: some View {
        NavigationView {
            Form {
                Section("Contact Information") {
                    TextField("Name", text: $name)

                    Toggle("Has Birthday", isOn: $hasBirthday)

                    if hasBirthday {
                        DatePicker("Birthday",
                                   selection: $birthday,
                                   displayedComponents: .date)
                    }
                }

                Section("Check-in Frequency") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(ContactFrequency.allCases, id: \.self) { freq in
                            Text(freq.displayName).tag(freq)
                        }
                        Text("Custom").tag(ContactFrequency.custom(days: customDays))
                    }

                    if case .custom = frequency {
                        Stepper("Every \(customDays) days", value: $customDays, in: 1...365)
                            .onChange(of: customDays) { oldValue, newValue in
                                frequency = .custom(days: newValue)
                            }
                    }
                }

                Section("Reminders") {
                    Toggle("Enable Reminders", isOn: $reminderEnabled)

                    if reminderEnabled {
                        Label("You'll be notified to check in based on your chosen frequency", systemImage: "bell.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveContact()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveContact() {
        let contact = Contact(
            name: name,
            birthday: hasBirthday ? birthday : nil,
            frequency: frequency,
            notes: notes,
            reminderEnabled: reminderEnabled
        )

        contactStore.addContact(contact)
        dismiss()
    }
}

struct EditContactView: View {
    @EnvironmentObject var contactStore: ContactStore
    @Environment(\.dismiss) var dismiss

    let contact: Contact

    @State private var name: String
    @State private var birthday: Date
    @State private var hasBirthday: Bool
    @State private var frequency: ContactFrequency
    @State private var customDays: Int
    @State private var notes: String
    @State private var reminderEnabled: Bool

    init(contact: Contact) {
        self.contact = contact
        _name = State(initialValue: contact.name)
        _birthday = State(initialValue: contact.birthday ?? Date())
        _hasBirthday = State(initialValue: contact.birthday != nil)
        _frequency = State(initialValue: contact.frequency)
        _customDays = State(initialValue: contact.frequency.days)
        _notes = State(initialValue: contact.notes)
        _reminderEnabled = State(initialValue: contact.reminderEnabled)
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Contact Information") {
                    TextField("Name", text: $name)

                    Toggle("Has Birthday", isOn: $hasBirthday)

                    if hasBirthday {
                        DatePicker("Birthday",
                                   selection: $birthday,
                                   displayedComponents: .date)
                    }
                }

                Section("Check-in Frequency") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(ContactFrequency.allCases, id: \.self) { freq in
                            Text(freq.displayName).tag(freq)
                        }
                        Text("Custom").tag(ContactFrequency.custom(days: customDays))
                    }

                    if case .custom = frequency {
                        Stepper("Every \(customDays) days", value: $customDays, in: 1...365)
                            .onChange(of: customDays) { oldValue, newValue in
                                frequency = .custom(days: newValue)
                            }
                    }
                }

                Section("Reminders") {
                    Toggle("Enable Reminders", isOn: $reminderEnabled)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Edit Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveContact()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveContact() {
        var updatedContact = contact
        updatedContact.name = name
        updatedContact.birthday = hasBirthday ? birthday : nil
        updatedContact.frequency = frequency
        updatedContact.notes = notes
        updatedContact.reminderEnabled = reminderEnabled

        contactStore.updateContact(updatedContact)
        dismiss()
    }
}

#Preview {
    AddContactView()
        .environmentObject(ContactStore())
}
