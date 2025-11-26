# News App

A Flutter-based news application that provides the latest news from various categories, regions, and languages.

## Features

- **Latest News**: Browse the most recent news articles
- **Categories**: Filter news by different categories (technology, business, sports, etc.)
- **Regions**: Get news from specific countries/regions
- **Languages**: Filter news by language
- **Offline Support**: Fallback data when API is unavailable
- **Modern UI**: Dark theme with clean, intuitive interface

## Screenshots

The app features a bottom navigation with four main sections:
1. Latest News - Shows the most recent articles
2. Categories - Browse news by category
3. Region - Filter news by country/region
4. Languages - Filter news by language

## Getting Started

### Prerequisites

- Flutter SDK (3.6.1 or higher)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or Physical Device
- Firebase project (for authentication)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd news_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Set up Firebase:
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication with Email/Password provider
   - Download and place `google-services.json` in `android/app/`
   - The `firebase_options.dart` file should be configured for your project

4. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── splash_screen.dart        # Splash screen
├── home_screean.dart         # Main home screen with navigation
├── latest_news.dart          # News listing and detail screens
├── categories.dart           # Categories screen
├── region.dart              # Regions screen
├── language_list.dart       # Languages screen
├── data/
│   └── models/
│       ├── news_response.dart    # News data models
│       ├── categoties.dart       # Categories model
│       ├── region.dart           # Region model
│       └── language.dart         # Language model
└── services/
    └── remote_services.dart      # API services
```

## API Configuration

The app uses the Currents API for news data. The API key is configured in `lib/services/remote_services.dart`.

**Note**: The current API key is for demonstration purposes. For production use, please:
1. Visit [Currents API](https://currentsapi.services/)
2. Sign up for a free API key
3. Replace the API key in `ApiConfig.apiKey`

## Features

### Authentication
- Firebase Authentication integration
- Email/password login and registration
- Password reset functionality
- Automatic authentication state management
- Secure user session handling

### News Display
- Infinite scrolling for news articles
- News detail view with full article information
- Image handling with fallback to app logo
- Formatted date display

### Error Handling
- Network error handling with user-friendly messages
- Fallback data when API is unavailable
- Retry functionality for failed requests
- Authentication error handling

### UI/UX
- Dark theme with blue accent colors
- Responsive design
- Loading indicators
- Error states with retry options
- Smooth authentication flow

## Dependencies

- `flutter`: Core Flutter framework
- `http`: For API requests
- `intl`: For date formatting
- `cupertino_icons`: For iOS-style icons
- `firebase_core`: Firebase core functionality
- `firebase_auth`: Firebase Authentication
- `provider`: State management
- `shared_preferences`: Local storage

## Troubleshooting

### Common Issues

1. **API Errors**: If you see API errors, the app will show fallback data
2. **Network Issues**: The app handles network errors gracefully
3. **Build Issues**: Make sure you have the correct Flutter version

### Getting Your Own API Key

1. Go to [Currents API](https://currentsapi.services/)
2. Create a free account
3. Get your API key
4. Replace the API key in `lib/services/remote_services.dart`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source and available under the [MIT License](LICENSE).

## Support

If you encounter any issues or have questions, please open an issue in the repository.
