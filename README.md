# Dinder

Dinder helps you decide what to eat. It presents a random recipe from TheMealDB as a swipeable card: swipe right to keep it, or left to see another. Tap a recipe to view its photo, ingredients, and instructions.

## Screenshots

_Add screenshots or a short GIF of the welcome screen, swipe flow, and recipe details here._

## Features

- Fetches full random recipes from TheMealDB.
- Prefetches a small queue of meals and warms their images to reduce wait time while swiping.
- Uses swipe gestures to accept or skip recipes, with animated card movement and direction feedback.
- Shows a custom cooking animation while the first recipe loads.
- Opens recipe details in an overlay so users can return to the same card.
- Provides loading, retry, and image fallback states.

## Data source

Dinder uses TheMealDB's public random meal endpoint:

```text
https://www.themealdb.com/api/json/v1/1/random.php
```

The app currently uses TheMealDB's development key `1`. Review TheMealDB's current terms and API requirements before public distribution. Internet access is required to fetch meals and recipe photos.

The Dinder logo includes a bundled spaghetti plate image from [Rawpixel](https://www.rawpixel.com/image/12160710/png-white-background).

## Architecture

The application follows MVVM with Provider for state binding. Repository access keeps HTTP and JSON parsing out of the widget tree.

```text
Views
  MealPlannerScreen, RecipeDetailScreen, meal and loading widgets
       | observe state and invoke commands
       v
ViewModel
  MealPlannerViewModel
  loading/error states, current meal, swipe decisions, queue and reset
       | MealRepository interface
       v
Data source
  TheMealDbRepository
  HTTP request and API response mapping
       |
       v
Model
  Meal
```

## Project structure

```text
lib/
  main.dart
  src/
    data/         repository interface and TheMealDB implementation
    models/       recipe data model
    viewmodels/   application state and meal selection logic
    views/        screens and reusable widgets
test/
  widget_test.dart
  meal_planner_view_model_test.dart
```

## Run locally

Requirements: Flutter and Dart versions compatible with the SDK constraint in `pubspec.yaml`.

```sh
flutter pub get
flutter run
```

## Tests

The project includes three widget tests covering the welcome screen, loading a recipe, and swiping to the next recipe, plus a ViewModel test for meal selection.

```sh
flutter test
```

## Demo

_Add the 3–5 minute project demonstration video link here._
