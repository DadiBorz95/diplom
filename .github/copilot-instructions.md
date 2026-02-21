# Copyilot Instructions for Auto Service Management App

## Project Overview
This is a Flutter mobile application for managing auto service operations. It includes features for managing client records, vehicle information, service appointments, employee management, notifications, and financial reporting.

## Project Setup Information
- **Framework**: Flutter 3.10.7+
- **Language**: Dart
- **State Management**: Provider pattern
- **Database**: SQLite with sqflite
- **Localization**: Russian (intl package)

## Key Features Implemented
1. Client Management (ProfileScreen)
2. Appointment Scheduling (AddAppointmentScreen, AppointmentsScreen)
3. Service Management
4. Financial Reporting (ReportsScreen)
5. Notifications System
6. Real-time Status Updates

## Project Structure
```
lib/
├── models/          # Data models (Client, Vehicle, Service, etc.)
├── screens/         # UI screens
├── widgets/         # Reusable widgets
├── providers/       # State management
├── services/        # Business logic
├── utils/           # Utilities (formatting, validation)
└── main.dart        # Entry point
```

## Database Schema
- **clients**: Client information
- **vehicles**: Vehicle records linked to clients
- **serviceTypes**: Available services with pricing
- **employees**: Staff information
- **appointments**: Service appointments
- **notifications**: System notifications

## Key Dependencies
- provider: ^6.1.0 (state management)
- sqflite: ^2.3.3 (database)
- flutter_local_notifications: ^16.1.0 (push notifications)
- intl: ^0.19.0 (localization)
- table_calendar: ^3.1.0 (calendar widget)

## Code Standards
- Use ChangeNotifier for providers
- All database operations in DatabaseService
- Format dates using DateFormatUtil
- Format currency using CurrencyFormatUtil
- Validate forms before submission
- Handle errors with try-catch blocks

## How to Build and Run
```bash
cd autoservice_app
flutter pub get
flutter run
```

## Common Commands
- `flutter analyze` - Check for code issues
- `flutter test` - Run tests
- `flutter build apk` - Build Android APK
- `flutter build ios` - Build iOS app

## Important Notes
- All UI text is in Russian
- Using Material 3 design
- Database is created automatically on first run
- Notifications require proper initialization on main()
- Provider should be initialized in MultiProvider at app root

## Development Guidelines
1. Keep screens focused on UI only
2. Put business logic in services and providers
3. Use Consumer widgets for state updates
4. Always validate user input
5. Handle navigation using named routes
6. Use proper error handling
7. Follow Dart style guide conventions
