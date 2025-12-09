//
//  ContentView.swift
//  CheckInReminder
//
//  Main view displaying contacts and reminders
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var contactStore: ContactStore
    @State private var showingAddContact = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ContactListView()
                .tabItem {
                    Label("Contacts", systemImage: "person.2.fill")
                }
                .tag(0)

            RemindersView()
                .tabItem {
                    Label("Reminders", systemImage: "bell.fill")
                }
                .tag(1)

            BirthdaysView()
                .tabItem {
                    Label("Birthdays", systemImage: "gift.fill")
                }
                .tag(2)
        }
    }
}

struct ContactListView: View {
    @EnvironmentObject var contactStore: ContactStore
    @State private var showingAddContact = false
    @State private var searchText = ""

    var filteredContacts: [Contact] {
        if searchText.isEmpty {
            return contactStore.contacts
        } else {
            return contactStore.contacts.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                if contactStore.contacts.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "person.2.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No contacts yet")
                            .font(.title2)
                            .foregroundColor(.gray)

                        Text("Add people you want to stay in touch with")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Button(action: { showingAddContact = true }) {
                            Label("Add Your First Contact", systemImage: "plus.circle.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(filteredContacts) { contact in
                            NavigationLink(destination: ContactDetailView(contact: contact)) {
                                ContactRowView(contact: contact)
                            }
                        }
                        .onDelete(perform: deleteContacts)
                    }
                    .searchable(text: $searchText, prompt: "Search contacts")
                }
            }
            .navigationTitle("My People")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddContact = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddContact) {
                AddContactView()
            }
        }
    }

    private func deleteContacts(at offsets: IndexSet) {
        for index in offsets {
            let contact = filteredContacts[index]
            contactStore.deleteContact(contact)
        }
    }
}

struct ContactRowView: View {
    let contact: Contact

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(contact.name)
                    .font(.headline)

                if contact.hasBirthdayComingUp {
                    Image(systemName: "gift.fill")
                        .foregroundColor(.pink)
                        .font(.caption)
                }

                Spacer()

                Text(contact.frequency.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }

            if let lastContact = contact.lastContactDate {
                Text("Last contacted: \(lastContact, style: .relative) ago")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("Never contacted")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if let nextReminder = contact.nextReminderDate, contact.reminderEnabled {
                HStack {
                    Image(systemName: "bell.fill")
                        .font(.caption2)
                    Text("Next reminder: \(nextReminder, style: .relative)")
                }
                .font(.caption)
                .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .environmentObject(ContactStore())
}
