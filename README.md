# SMARTDash - Environment Monitoring System

A Flutter-based mobile application for monitoring environmental conditions including CO₂ levels, temperature, and humidity.

## Features

- **Real-time Monitoring**: Track CO₂, temperature, and humidity levels
- **User Authentication**: Secure login system with role-based access
- **Remember Me Functionality**: Auto-login feature for convenience
- **Dark/Light Theme**: Customizable UI themes
- **Notifications**: Real-time alerts for critical readings
- **Admin Panel**: Special features for administrators
- **Historical Data**: View past sensor readings and trends

## Remember Me Functionality

The app includes a "Remember Me" feature that allows users to stay logged in between app sessions:

### How it works:
1. **Login with Remember Me**: When users check the "Remember Me" checkbox during login, their credentials are securely saved
2. **Auto-login**: On subsequent app launches, if "Remember Me" was enabled, the app automatically logs in the user
3. **Credential Loading**: Saved credentials are pre-filled in the login form for convenience
4. **Secure Logout**: When users log out, all saved credentials are cleared for security

### Security Features:
- Credentials are stored locally using SharedPreferences
- Logout clears all saved data
- No credentials are stored in plain text in the database
- Auto-login only works if "Remember Me" was explicitly enabled

### User Experience:
- Visual feedback when credentials are loaded from "Remember Me"
- Seamless app startup for returning users
- Easy logout option that clears all saved data
- No password exposure in the UI

## Getting Started

1. Clone the repository
2. Install Flutter dependencies: `flutter pub get`
3. Configure Firebase (see Firebase setup below)
4. Run the app: `flutter run`

## Firebase Setup

1. Create a Firebase project
2. Add Android/iOS apps to your Firebase project
3. Download and place the configuration files:
   - `google-services.json` for Android
   - `GoogleService-Info.plist` for iOS
4. Enable Realtime Database in Firebase Console
5. Set up database rules for security

## Demo Users

The app includes demo users for testing:
- **Admin**: admin@smartdash.com (role: admin)
- **User**: user@smartdash.com (role: user)

## Dependencies

- Flutter SDK
- Firebase Core, Database, and Messaging
- Provider for state management
- SharedPreferences for local storage
- Intl for date formatting
- Timezone for timezone handling

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.




