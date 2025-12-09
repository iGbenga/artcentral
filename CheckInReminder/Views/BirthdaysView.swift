//
//  BirthdaysView.swift
//  CheckInReminder
//
//  View showing upcoming birthdays
//

import SwiftUI

struct BirthdaysView: View {
    @EnvironmentObject var contactStore: ContactStore

    var contactsWithBirthdays: [Contact] {
        contactStore.contacts
            .filter { $0.birthday != nil }
            .sorted {
                ($0.daysUntilBirthday ?? Int.max) < ($1.daysUntilBirthday ?? Int.max)
            }
    }

    var body: some View {
        NavigationView {
            ZStack {
                if contactsWithBirthdays.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "gift.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No birthdays tracked")
                            .font(.title2)
                            .foregroundColor(.gray)

                        Text("Add birthday information to your contacts to see upcoming birthdays")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                } else {
                    List {
                        Section {
                            ForEach(contactsWithBirthdays.prefix(5)) { contact in
                                NavigationLink(destination: ContactDetailView(contact: contact)) {
                                    BirthdayRowView(contact: contact)
                                }
                            }
                        } header: {
                            Text("Upcoming Birthdays")
                        }

                        if contactsWithBirthdays.count > 5 {
                            Section {
                                ForEach(Array(contactsWithBirthdays.dropFirst(5))) { contact in
                                    NavigationLink(destination: ContactDetailView(contact: contact)) {
                                        BirthdayRowView(contact: contact)
                                    }
                                }
                            } header: {
                                Text("Later This Year")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Birthdays")
        }
    }
}

struct BirthdayRowView: View {
    let contact: Contact

    var birthdayText: String {
        guard let birthday = contact.birthday else { return "" }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.month, .day], from: birthday)

        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d"

        var dateComponents = DateComponents()
        dateComponents.month = components.month
        dateComponents.day = components.day
        dateComponents.year = calendar.component(.year, from: Date())

        if let date = calendar.date(from: dateComponents) {
            return formatter.string(from: date)
        }

        return ""
    }

    var isComingSoon: Bool {
        guard let days = contact.daysUntilBirthday else { return false }
        return days <= 7
    }

    var body: some View {
        HStack {
            Image(systemName: isComingSoon ? "gift.fill" : "gift")
                .foregroundColor(isComingSoon ? .pink : .blue)
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                Text(contact.name)
                    .font(.headline)

                Text(birthdayText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if let days = contact.daysUntilBirthday {
                VStack(alignment: .trailing, spacing: 2) {
                    if days == 0 {
                        Text("Today!")
                            .font(.headline)
                            .foregroundColor(.pink)
                    } else if days == 1 {
                        Text("Tomorrow")
                            .font(.headline)
                            .foregroundColor(.pink)
                    } else {
                        Text("\(days)")
                            .font(.title2)
                            .fontWeight(isComingSoon ? .bold : .regular)
                            .foregroundColor(isComingSoon ? .pink : .primary)

                        Text(days == 1 ? "day" : "days")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    BirthdaysView()
        .environmentObject(ContactStore())
}
