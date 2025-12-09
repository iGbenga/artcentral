//
//  RemindersView.swift
//  CheckInReminder
//
//  View showing upcoming reminders
//

import SwiftUI

struct RemindersView: View {
    @EnvironmentObject var contactStore: ContactStore

    var body: some View {
        NavigationView {
            ZStack {
                if contactStore.upcomingReminders.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No upcoming reminders")
                            .font(.title2)
                            .foregroundColor(.gray)

                        Text("Add contacts and enable reminders to see them here")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(groupedReminders.keys.sorted(), id: \.self) { section in
                            Section(header: Text(section)) {
                                ForEach(groupedReminders[section] ?? []) { contact in
                                    NavigationLink(destination: ContactDetailView(contact: contact)) {
                                        ReminderRowView(contact: contact)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reminders")
        }
    }

    private var groupedReminders: [String: [Contact]] {
        var groups: [String: [Contact]] = [:]
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        for contact in contactStore.upcomingReminders {
            guard let reminderDate = contact.nextReminderDate else { continue }

            let section: String
            let daysDifference = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: reminderDate)).day ?? 0

            switch daysDifference {
            case 0:
                section = "Today"
            case 1:
                section = "Tomorrow"
            case 2...7:
                section = "This Week"
            case 8...30:
                section = "This Month"
            default:
                section = "Later"
            }

            if groups[section] == nil {
                groups[section] = []
            }
            groups[section]?.append(contact)
        }

        return groups
    }
}

struct ReminderRowView: View {
    let contact: Contact

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(.orange)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 4) {
                    Text(contact.name)
                        .font(.headline)

                    if let nextReminder = contact.nextReminderDate {
                        Text(nextReminder, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if let nextReminder = contact.nextReminderDate {
                        Text(nextReminder, style: .relative)
                            .font(.caption)
                            .foregroundColor(.orange)
                    }

                    Text(contact.frequency.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                }
            }

            if let lastContact = contact.lastContactDate {
                Text("Last contacted \(lastContact, style: .relative) ago")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    RemindersView()
        .environmentObject(ContactStore())
}
