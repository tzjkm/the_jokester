# The Jokester

A Flutter joke app with categories, full-text search, favourites, user-submitted jokes, and optional daily joke notifications.

## Getting started

```bash
flutter pub get
flutter run
```

## Configuration

Before enabling the rating prompt and the drawer's Share/Feedback links, set `AppConfig.storeUrl` and `AppConfig.feedbackUrl` in `lib/config/app_config.dart`. While they are empty, those actions show an informational message instead of opening an unrelated listing.

For Android release builds, replace the placeholder `applicationId` and debug signing config in `android/app/build.gradle` with your own app ID and release keystore.
