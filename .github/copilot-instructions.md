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
<<<<<<< HEAD
  # Copilot Instructions for News App

  Purpose: give an AI coding agent the minimal, project-specific knowledge to be productive working on this Flutter app.

  Quick facts
  - Language: Dart (Flutter)
  - App entry: `lib/main.dart` (initializes `ThemeProvider`, starts at `SplashScreen`)
  - Main screens: `lib/home_screen.dart`, `lib/latest_news.dart`, `lib/categories.dart`, `lib/region.dart`, `lib/language_list.dart`
  - Models: `lib/data/models/` (note: file `categoties.dart` contains `CategoryModel` — filename is misspelled)
  - API & parsing: `lib/services/remote_services.dart` (Currents API primary; robust RSS fallback + image heuristics)

  Core architecture & data flow (brief)
  - Presentation: stateless/stateful widgets in `lib/` show lists and details.
  - Networking: `remote_services.dart` exposes services (NewsService, CategoryService, RegionService, LanguageService, NewsSearch) that return model objects.
  - Fallbacks: Currents API is primary; when it returns non-200 or status != 'ok' the code falls back to RSS parsing via `_fetchRssFallback`.
  - Image resolution: multiple heuristics are used (_extractFirstImageFromHtmlLocal, _tryGoogleNewsImageExtraction, _generatePlaceholderImageUrl) — reuse these helpers to keep consistent UX.

  Developer workflows (must-know commands)
  - After any dependency change: `flutter pub get` (resolves Flutter SDK imports the analyzer needs).
  - Run analyzer: `flutter analyze`.
  - Run tests: `flutter test` or `flutter test test/widget_test.dart` (the repo has widget tests that mount `SplashScreen`).
  - Run on device/emulator: `flutter run`.

  Project-specific conventions & gotchas
  - Theme: `ThemeProvider` (see `lib/theme_provider.dart`) is initialized async in `main.dart` — follow its pattern (await initializeTheme) when changing theme logic.
  - Timers in widgets: `SplashScreen` uses timers for animations/navigation. Tests will fail if timers remain pending; always store/cancel timers in `dispose()` (we changed `SplashScreen` to cancel timers).
  - Web/CORS: `_corsAwareGet` in `remote_services.dart` tries proxies (`allorigins`, `thingproxy`) for web builds. Keep this pattern if adding network calls that must work on the web.
  - API keys: Currents API key is currently inlined in `remote_services.dart`. Do NOT hardcode new secrets; prefer documenting where keys belong or reading from env/config.
  - File naming: there is an existing misspelling `lib/data/models/categoties.dart` — consider renaming but update imports everywhere.

  Where to look for examples
  - Animated lists & transitions: `lib/categories.dart` (CategoryCard animations), `lib/home_screen.dart` (bottom bar animation), `lib/splash_screen.dart` (entry animations + timers).
  - Network and parsing: `lib/services/remote_services.dart` (search, fallback, RSS parsing and image heuristics).
  - Models parsing: `lib/data/models/news_response.dart`, `lib/data/models/categoties.dart`, `lib/data/models/language.dart`.

  Checklist for code edits (AI agent actionable steps)
  1. Run `flutter pub get`.
  2. Make changes; update imports if renaming files (search for old name across repo).
  3. Run `flutter analyze` and `flutter test`.
  4. If you change widgets that start timers/AnimationControllers:
     - store any Timer returned by `Timer()` and cancel it in `dispose()`
     - dispose AnimationControllers in `dispose()`
  5. For network changes:
     - reuse `_corsAwareGet` for web-safe GETs
     - reuse RSS fallback & image helpers for consistent behavior
  6. Avoid committing secrets. If modified, document where to put API keys.

  If this file looks OK, I can:
  - Rename `categoties.dart` -> `categories.dart` and update imports across the project.
  - Add a short `DEVELOPER.md` with run/debug/test commands for the repo.

  If anything above is unclear or you want more examples/extractions (e.g., model field docs, explicit test run examples), tell me which area to expand.
=======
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
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
