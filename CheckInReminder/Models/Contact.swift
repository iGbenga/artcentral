//
//  Contact.swift
//  CheckInReminder
//
//  Data model for a person to check in with
//

import Foundation

struct Contact: Identifiable, Codable {
    var id: UUID
    var name: String
    var birthday: Date?
    var frequency: ContactFrequency
    var lastContactDate: Date?
    var notes: String
    var reminderEnabled: Bool

    init(id: UUID = UUID(),
         name: String,
         birthday: Date? = nil,
         frequency: ContactFrequency = .weekly,
         lastContactDate: Date? = nil,
         notes: String = "",
         reminderEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.birthday = birthday
        self.frequency = frequency
        self.lastContactDate = lastContactDate
        self.notes = notes
        self.reminderEnabled = reminderEnabled
    }

    /// Calculate the next reminder date based on frequency and last contact
    var nextReminderDate: Date? {
        guard reminderEnabled else { return nil }

        let baseDate = lastContactDate ?? Date()

        switch frequency {
        case .daily:
            return Calendar.current.date(byAdding: .day, value: 1, to: baseDate)
        case .weekly:
            return Calendar.current.date(byAdding: .day, value: 7, to: baseDate)
        case .biweekly:
            return Calendar.current.date(byAdding: .day, value: 14, to: baseDate)
        case .monthly:
            return Calendar.current.date(byAdding: .month, value: 1, to: baseDate)
        case .quarterly:
            return Calendar.current.date(byAdding: .month, value: 3, to: baseDate)
        case .custom(let days):
            return Calendar.current.date(byAdding: .day, value: days, to: baseDate)
        }
    }

    /// Check if birthday is coming up in the next 7 days
    var hasBirthdayComingUp: Bool {
        guard let birthday = birthday else { return false }

        let calendar = Calendar.current
        let today = Date()

        // Get this year's birthday
        var components = calendar.dateComponents([.month, .day], from: birthday)
        components.year = calendar.component(.year, from: today)

        guard let thisYearBirthday = calendar.date(from: components) else { return false }

        // Check if birthday is within next 7 days
        let daysDifference = calendar.dateComponents([.day], from: today, to: thisYearBirthday).day ?? 0
        return daysDifference >= 0 && daysDifference <= 7
    }

    /// Days until next birthday
    var daysUntilBirthday: Int? {
        guard let birthday = birthday else { return nil }

        let calendar = Calendar.current
        let today = Date()

        var components = calendar.dateComponents([.month, .day], from: birthday)
        components.year = calendar.component(.year, from: today)

        guard var thisYearBirthday = calendar.date(from: components) else { return nil }

        // If birthday has passed this year, get next year's
        if thisYearBirthday < today {
            thisYearBirthday = calendar.date(byAdding: .year, value: 1, to: thisYearBirthday)!
        }

        return calendar.dateComponents([.day], from: today, to: thisYearBirthday).day
    }
}

enum ContactFrequency: Codable, Hashable, CaseIterable {
    case daily
    case weekly
    case biweekly
    case monthly
    case quarterly
    case custom(days: Int)

    var displayName: String {
        switch self {
        case .daily:
            return "Daily"
        case .weekly:
            return "Weekly"
        case .biweekly:
            return "Every 2 Weeks"
        case .monthly:
            return "Monthly"
        case .quarterly:
            return "Every 3 Months"
        case .custom(let days):
            return "Every \(days) days"
        }
    }

    var days: Int {
        switch self {
        case .daily:
            return 1
        case .weekly:
            return 7
        case .biweekly:
            return 14
        case .monthly:
            return 30
        case .quarterly:
            return 90
        case .custom(let days):
            return days
        }
    }

    static var allCases: [ContactFrequency] {
        [.daily, .weekly, .biweekly, .monthly, .quarterly]
    }
}
