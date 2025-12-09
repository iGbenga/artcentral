//
//  CheckInReminderApp.swift
//  CheckInReminder
//
//  A simple iOS app to remind users to check in with loved ones
//

import SwiftUI
import UserNotifications

@main
struct CheckInReminderApp: App {
    @StateObject private var contactStore = ContactStore()

    init() {
        // Request notification permissions on launch
        requestNotificationPermissions()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(contactStore)
        }
    }

    private func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
}
