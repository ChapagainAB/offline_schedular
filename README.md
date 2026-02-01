# Offline Scheduler 📅

A beautiful and intuitive Flutter mobile application for managing events and schedules offline. Never lose track of your daily events, shifts, classes, or personal reminders.

## Features ✨

- **📱 Offline-First**: All data stored locally on your device using Hive database
- **📅 Multiple Views**: 
  - **Today View** with event summaries (passed & upcoming)
  - **Weekly View** with organized list layout
  - **Monthly Calendar** with line-decorated dates
- **🔔 Smart Notifications**: Schedule reminders for your events
- **🔍 Event Search**: Quickly find events by title or category
- **🎨 Category Organization**: Organize events by shift, school, or personal
- **⏱️ Recurring Events**: Set up repeating events with custom intervals
- **🎯 Conflict Detection**: Get alerts when events overlap
- **💾 Persistent Storage**: All data saved locally, no cloud dependency

## Screenshots 📸

### Today View
- Event count dashboard (passed vs upcoming)
- Passed events shown with light styling
- Upcoming events highlighted in dark orange
- Quick access to edit or delete events

### Monthly Calendar
- Line-decorated date boxes
- Today's date highlighted in orange
- Long-press dates to see event details popup
- Visual indicators for days with events

### Weekly View
- Clean list-style layout
- Days organized with dates and events
- Today's day highlighted with border
- All events displayed with times

## Getting Started 🚀

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / Xcode (for running on devices)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/offline_schedular.git
   cd offline_schedular
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Project Structure 📁

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── event.dart           # Event data model
├── providers/
│   └── event_provider.dart  # State management
├── screens/
│   ├── home_screen.dart     # Today view
│   ├── schedules_screen.dart # Weekly & monthly views
│   ├── event_form_screen.dart # Event creation/editing
│   ├── event_search_delegate.dart # Search functionality
│   └── root_screen.dart     # Main navigation
├── services/
│   ├── hive_service.dart    # Local database operations
│   └── notification_service.dart # Push notifications
└── widgets/
    ├── event_tile.dart      # Event display widget
    ├── monthly_calendar.dart # Calendar widget
    └── event_search_delegate.dart # Search delegate
```

## Dependencies 📦

- **flutter_riverpod** - State management
- **hive** & **hive_flutter** - Local database
- **uuid** - Unique ID generation
- **intl** - Internationalization
- **flutter_local_notifications** - Push notifications
- **timezone** - Timezone handling

## Key Features in Detail 🔍

### Event Management
- Create, edit, and delete events
- Set event duration and reminders
- Categorize events (shift, school, personal)
- Support for recurring events with custom repeat intervals

### Smart Notifications
- Schedule exact or inexact alarms
- Customizable reminder times (10min, 30min, 1hr, 24hrs)
- Automatic notification cleanup

### User Interface
- Intuitive floating action button navigation
- Real-time event search
- Responsive design for all device sizes
- Light and clean UI with orange accent color

### Data Persistence
- Automatic local storage with Hive
- No internet connection required
- Instant data sync across app sessions

## Usage 💡

### Adding an Event
1. Tap the orange floating **+** button
2. Fill in event details (title, category, time, reminder)
3. Toggle recurring if needed
4. Save your event

### Searching Events
1. Tap the search icon in the app bar
2. Type event title or category
3. Tap on result to view or edit

### Viewing Events
- **Today**: See all events for today with passed/upcoming separation
- **Weekly**: View 7-day week with organized event list
- **Monthly**: Overview of entire month, long-press dates for details

### Managing Reminders
- Set reminder time when creating event
- Receive notification at scheduled time
- Dismiss or reschedule from notification

## Configuration 🔧

### Android Permissions
The app requires:
- `SCHEDULE_EXACT_ALARM` - For precise notification scheduling
- `POST_NOTIFICATIONS` - For notification display
- `READ_CALENDAR` / `WRITE_CALENDAR` - Optional, for system calendar integration

### iOS Configuration
- Configure notifications in `ios/Runner/Info.plist`
- Enable background modes if needed

## Testing 🧪

Run tests with:
```bash
flutter test
```

## Troubleshooting 🐛

### Notifications Not Working
- Ensure permissions are granted
- Check Android desugaring is enabled in `build.gradle`
- Verify timezone configuration

### Events Not Saving
- Check Hive database initialization
- Ensure storage permissions are granted
- Clear app cache and retry

### Performance Issues
- Limit recurring event repetitions
- Archive old events to reduce database size

## Future Enhancements 🚧

- [ ] Cloud sync with Firebase
- [ ] Event categories with custom colors
- [ ] Backup and restore functionality
- [ ] Export to calendar formats
- [ ] Dark mode support
- [ ] Multiple language support
- [ ] Widget for home screen
- [ ] Event templates

## Contributing 🤝

Contributions are welcome! Please feel free to submit a Pull Request.

## License 📄

This project is licensed under the MIT License - see the LICENSE file for details.

## Author 👨‍💻

Created with ❤️ by [Your Name]

## Support 💬

For issues, questions, or suggestions, please open an issue on GitHub.

---

**Star ⭐ this repository if you find it helpful!**
