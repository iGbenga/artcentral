# Check-In Reminder App

A simple and heartwarming iOS app that helps you stay connected with the people who matter most. Never forget to check in with loved ones, send birthday wishes, or share kind messages.

## Features

### Core Functionality
- **Contact Management**: Add and manage people you want to stay in touch with
- **Customizable Frequencies**: Set how often you want to be reminded to reach out (daily, weekly, biweekly, monthly, quarterly, or custom intervals)
- **Smart Reminders**: Automatic notifications based on your chosen frequency for each contact
- **Birthday Tracking**: Never miss a birthday again with dedicated birthday reminders
- **Last Contact Tracking**: Keep track of when you last reached out to each person
- **Notes**: Add personal notes to remember important details about each contact

### Three Main Views

1. **Contacts Tab**:
   - View all your contacts in one place
   - See at-a-glance when you last contacted someone
   - Quick access to contact details and actions

2. **Reminders Tab**:
   - Organized view of upcoming check-in reminders
   - Grouped by urgency (Today, Tomorrow, This Week, etc.)
   - Never miss an opportunity to reach out

3. **Birthdays Tab**:
   - Upcoming birthdays sorted by date
   - Countdown to each birthday
   - Visual indicators for birthdays coming up soon

### Key Features
- **Local Data Storage**: Your contact information stays private on your device
- **Notification Permissions**: Opt-in notifications to remind you to check in
- **Flexible Scheduling**: Customize how often you want to be reminded for each person
- **Mark as Contacted**: Easy one-tap to update when you've reached out
- **Beautiful UI**: Clean, intuitive SwiftUI interface

## Requirements

- iOS 16.0 or later
- Xcode 14.0 or later
- Swift 5.9 or later

## Project Structure

```
CheckInReminder/
├── CheckInReminderApp.swift          # App entry point
├── Models/
│   ├── Contact.swift                 # Contact data model
│   └── ContactStore.swift            # Data persistence & notifications
├── Views/
│   ├── ContentView.swift             # Main tab view
│   ├── AddContactView.swift          # Add/Edit contact forms
│   ├── ContactDetailView.swift       # Contact details & actions
│   ├── RemindersView.swift           # Upcoming reminders view
│   └── BirthdaysView.swift           # Birthday tracking view
├── Assets.xcassets/                  # App assets
└── Info.plist                        # App configuration
```

## How to Use

1. **Open Xcode** and open the `CheckInReminder.xcodeproj` file
2. **Select your target device** or simulator
3. **Build and run** the project (⌘R)

### Adding Your First Contact

1. Tap the "+" button in the top right corner
2. Enter the person's name
3. (Optional) Add their birthday
4. Choose how frequently you want to be reminded to check in
5. Enable or disable reminders
6. Add any notes you want to remember
7. Tap "Save"

### Managing Contacts

- **View Details**: Tap on any contact to see full details
- **Edit**: In the contact detail view, tap "Edit Contact"
- **Delete**: In the contact detail view, tap "Delete Contact"
- **Mark as Contacted**: Update when you've reached out

### Notifications

The app will send you gentle reminders based on:
- Your chosen frequency for each contact
- Upcoming birthdays (at 9 AM on the birthday)

Grant notification permissions when prompted to receive these reminders.

## Technical Details

### Data Persistence
- Uses `UserDefaults` with JSON encoding for lightweight data storage
- Contacts are automatically saved when added, updated, or deleted

### Notifications
- Uses `UserNotifications` framework for local notifications
- Notifications are scheduled based on contact frequency
- Separate birthday notifications for contacts with birthdays
- Notifications are automatically rescheduled when contacts are updated

### Privacy
- All data is stored locally on the device
- No internet connection required
- No data is shared with external servers

## Future Enhancements

Potential features for future versions:
- iCloud sync across devices
- Contact photos
- Custom notification times
- Direct integration with Messages and Phone apps
- Widgets for quick glance at upcoming reminders
- Statistics on your check-in patterns
- Customizable notification messages
- Integration with system contacts

## License

This project is open source and available for personal and educational use.

## Support

This is a simple reminder app designed to help you maintain meaningful connections with the people who matter most in your life. Use it to spread kindness and stay connected!