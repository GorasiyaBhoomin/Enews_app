# Copilot Instructions for News App

## Project Overview
- **Type:** Flutter mobile app for browsing news by category, region, and language
- **Architecture:**
  - Main navigation via bottom bar (see `home_screen.dart`)
  - Screens: `latest_news.dart`, `categories.dart`, `region.dart`, `language_list.dart`
  - Data models in `lib/data/models/`
  - API integration in `lib/services/remote_services.dart` (Currents API)

## Key Workflows
- **Build:**
  - Run `flutter pub get` to fetch dependencies
  - Use `flutter run` to launch the app
- **Testing:**
  - Widget tests in `test/widget_test.dart`
- **API Key Setup:**
  - Configure API key in `lib/services/remote_services.dart` (see `ApiConfig.apiKey`)

## Patterns & Conventions
- **Error Handling:**
  - Network/API errors show fallback data and retry options (see `categories.dart`, `latest_news.dart`)
  - User-friendly error messages and loading indicators
- **UI:**
  - Dark theme with blue accent colors
  - Responsive layouts using Flutter widgets
- **Data Flow:**
  - API service fetches data, models parse responses, screens display content
- **Navigation:**
  - Use `Navigator.push` for screen transitions
  - Animated transitions for category cards

## Integration Points
- **External API:** Currents API for news data
- **Dependencies:**
  - `http` for network requests
  - `intl` for date formatting
  - `cupertino_icons` for iOS icons

## Examples
- **Category Screen:** Animated grid of categories, error/retry logic (`categories.dart`)
- **Latest News:** Infinite scroll, detail view, image fallback (`latest_news.dart`)
- **API Service:** Centralized API logic (`remote_services.dart`)

## File References
- `lib/main.dart`: App entry point
- `lib/home_screen.dart`: Main navigation
- `lib/data/models/`: Data models
- `lib/services/remote_services.dart`: API logic
- `lib/categories.dart`, `lib/latest_news.dart`: UI and data integration

---

**For AI agents:**
- Always run `flutter pub get` after changing dependencies
- Reference API key setup for API-related changes
- Follow error handling and UI patterns as shown in main screens
- Use provided models/services for data access

If any section is unclear or missing, please provide feedback for improvement.
