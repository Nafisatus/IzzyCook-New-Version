# IzzyCook

A Flutter mobile app for searching and saving recipes from around the world, powered by [TheMealDB API](https://www.themealdb.com/api.php).

## Description

IzzyCook helps beginners and students find recipes by name. Recipe data is fetched dynamically from the API and shown in a list that can be filtered by country of origin. Users can open a detail page to see ingredients and cooking instructions, save recipes to a Favorites page, view a summary of their saved recipes, and receive local notifications.

## Main Features

- Search recipes by keyword
- Filter recipes by country of origin
- Detail page: photo, category, ingredients with measures, and cooking steps
- Loading, success, and error states handled with `FutureBuilder`
- "Try Again" button when fetching data fails
- Favorites page with a heart button on every recipe (saved locally, so it stays after the app is closed)
- Summary information on the Favorites page: total saved recipes, most saved country, average ingredients, and easiest recipe
- Local notification when a recipe is added to favorites
- Scheduled cooking reminders (1 minute demo, 15 minutes, or 1 hour) that can be cancelled
- Bottom navigation between Recipes and Favorites

## Tech Stack

- Flutter & Dart
- [`http`](https://pub.dev/packages/http) for HTTP requests
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for local storage
- [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) for local notifications
- [`timezone`](https://pub.dev/packages/timezone) for scheduled notifications
- TheMealDB API: `https://www.themealdb.com/api/json/v1/1/search.php?s=<keyword>`

## Folder Structure

```
lib/
├── main.dart
├── models/meal.dart
├── services/
│   ├── meal_service.dart
│   ├── favorites_service.dart
│   └── notification_service.dart
├── screens/
│   ├── main_shell.dart
│   ├── home_screen.dart
│   ├── detail_screen.dart
│   └── favorites_screen.dart
├── utils/favorite_actions.dart
└── widgets/
    ├── meal_card.dart
    ├── favorite_button.dart
    └── error_view.dart
```

## How to Run

1. Make sure the Flutter SDK is installed (`flutter doctor`) and the Android SDK Platform 37 is available.
2. Clone the repository:
   ```bash
   git clone https://github.com/Nafisatus/IzzyCook-New-Version.git
   cd IzzyCook-New-Version
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Start an Android emulator or connect a device, then run:
   ```bash
   flutter run
   ```
5. Allow the notification permission when prompted (Android 13+).

## Notes

- The app is intended for Android. Notifications are configured for Android only.
- Recipe content from the API is in English, so the interface is also in English.