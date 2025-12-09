//
//  ContactStore.swift
//  CheckInReminder
//
//  Data persistence and management for contacts
//

import Foundation
import Combine

class ContactStore: ObservableObject {
    @Published var contacts: [Contact] = []

    private let saveKey = "SavedContacts"

    init() {
        loadContacts()
    }

    // MARK: - CRUD Operations

    func addContact(_ contact: Contact) {
        contacts.append(contact)
        saveContacts()
        scheduleNotification(for: contact)
    }

    func updateContact(_ contact: Contact) {
        if let index = contacts.firstIndex(where: { $0.id == contact.id }) {
            contacts[index] = contact
            saveContacts()

            // Cancel old notifications and reschedule
            cancelNotification(for: contact)
            scheduleNotification(for: contact)
        }
    }

    func deleteContact(_ contact: Contact) {
        contacts.removeAll { $0.id == contact.id }
        saveContacts()
        cancelNotification(for: contact)
    }

    func markAsContacted(_ contact: Contact) {
        var updatedContact = contact
        updatedContact.lastContactDate = Date()
        updateContact(updatedContact)
    }

    // MARK: - Persistence

    private func saveContacts() {
        if let encoded = try? JSONEncoder().encode(contacts) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadContacts() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Contact].self, from: data) {
            contacts = decoded

            // Reschedule all notifications on app launch
            contacts.forEach { scheduleNotification(for: $0) }
        }
    }

    // MARK: - Notifications

    func scheduleNotification(for contact: Contact) {
        guard contact.reminderEnabled,
              let nextDate = contact.nextReminderDate else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to check in!"
        content.body = "Reach out to \(contact.name) and send them a kind message 💛"
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: nextDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: contact.id.uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }

        // Schedule birthday notification if applicable
        if let birthday = contact.birthday {
            scheduleBirthdayNotification(for: contact, birthday: birthday)
        }
    }

    private func scheduleBirthdayNotification(for contact: Contact, birthday: Date) {
        let calendar = Calendar.current
        let today = Date()

        var components = calendar.dateComponents([.month, .day], from: birthday)
        components.year = calendar.component(.year, from: today)
        components.hour = 9 // 9 AM notification
        components.minute = 0

        guard let thisYearBirthday = calendar.date(from: components) else { return }

        // If birthday has passed, schedule for next year
        let birthdayDate = thisYearBirthday < today
            ? calendar.date(byAdding: .year, value: 1, to: thisYearBirthday)!
            : thisYearBirthday

        let content = UNMutableNotificationContent()
        content.title = "🎉 Birthday Alert!"
        content.body = "Today is \(contact.name)'s birthday! Don't forget to wish them well!"
        content.sound = .default

        let triggerComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: birthdayDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)

        let request = UNNotificationRequest(
            identifier: "\(contact.id.uuidString)-birthday",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling birthday notification: \(error.localizedDescription)")
            }
        }
    }

    func cancelNotification(for contact: Contact) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [
                contact.id.uuidString,
                "\(contact.id.uuidString)-birthday"
            ]
        )
    }

    // MARK: - Computed Properties

    var upcomingReminders: [Contact] {
        contacts
            .filter { $0.reminderEnabled && $0.nextReminderDate != nil }
            .sorted { ($0.nextReminderDate ?? Date.distantFuture) < ($1.nextReminderDate ?? Date.distantFuture) }
    }

    var upcomingBirthdays: [Contact] {
        contacts
            .filter { $0.birthday != nil }
            .sorted {
                ($0.daysUntilBirthday ?? Int.max) < ($1.daysUntilBirthday ?? Int.max)
            }
            .prefix(5)
            .map { $0 }
    }
}
