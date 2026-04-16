# 🎂 Birthday Reminder

A Flutter app to track birthdays with local notifications, WhatsApp integration, and custom reminder messages.

## Features

- 📅 **Birthday Tracking** - Store names, birthdays, phone numbers, and custom messages
- 🔔 **Local Notifications** - Get reminded at midnight on birthdays with yearly repeating notifications
- 📱 **WhatsApp Integration** - One-tap wish via WhatsApp with custom messages
- 🎨 **Modern UI** - Dark theme with gradient accents and smooth animations
- 🗄️ **SQLite Storage** - All data stored locally on device
- ⚙️ **Custom Notification Sounds** - Choose your own notification sound

## Screenshots

| Home Screen | Add Birthday | Settings |
|-------------|--------------|----------|
| *List of upcoming birthdays* | *Add new contact* | *Customize sound* |

## Tech Stack

- **Flutter** - UI framework
- **SQLite** - Local database (`sqflite`)
- **Local Notifications** - `flutter_local_notifications`
- **Timezone Support** - `timezone` package for accurate scheduling
- **WhatsApp Deep Links** - `url_launcher`

## Project Structure

```
birthday_reminder/
├── android/                          # Android platform files
│   ├── app/src/main/
│   │   ├── kotlin/com/example/birthday_reminder/
│   │   │   └── MainActivity.kt
│   │   ├── java/io/flutter/plugins/
│   │   │   └── GeneratedPluginRegistrant.java
│   │   └── res/mipmap-*/           # App icons
│   ├── build.gradle.kts
│   └── settings.gradle.kts
├── ios/                            # iOS platform files
│   └── Runner/
│       └── Assets.xcassets/        # iOS app icons
├── lib/                            # Dart source code
│   ├── main.dart                   # Main app with UI logic
│   ├── notification_service.dart   # Notification scheduling
│   ├── database_helper.dart        # SQLite database operations
│   ├── date_utils.dart             # Shared birthday calculation logic
│   └── settings_screen.dart        # Custom sound settings
├── test/                           # Unit tests
├── assets/                         # Static assets (sounds, images)
├── pubspec.yaml                    # Dependencies
├── README.md                       # This file
└── LICENSE                         # MIT License
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK / Xcode for iOS

### Installation

```bash
# Clone the repository
git clone <repo-url>
cd birthday_reminder

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Key Features Explained

### Birthday Calculation Logic

Both UI and notifications use the **same** calculation from `date_utils.dart`:

- `getNextBirthdayDate(date)` - Returns the next occurrence at midnight
- `getDaysUntilBirthday(date)` - Returns days remaining (0 = today, 1 = tomorrow)

### Notification Schedule

1. **Midnight notification** (12:00 AM) - Main birthday alert, repeats yearly
2. **Early reminder** (10:00 PM night before) - Only for birthdays > 1 day away

### Database Schema

```sql
CREATE TABLE birthdays(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  phone TEXT,
  birthday TEXT,  -- Format: dd/MM/yyyy
  message TEXT
);
```

## Permissions

The app requires these permissions:
- **Notifications** - For birthday reminders
- **Exact Alarms** - For precise midnight notifications

## License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file.

## Acknowledgments

- Flutter Team for the amazing framework
- Contributors to the notification and database packages
