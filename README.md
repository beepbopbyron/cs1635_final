# Dinder

Have you ever wanted to swipe on meals like youd swipe on a dating app? No? Me either! 

Introducing Dinder. Thr functionality is simple and very similar to dating apps. It pulls a cache of random meals from the api, and then displays them. Until you swipe right on a meal, you get a new refreshed meal each time you swipe left. Tapping on the meal provides the ingeredients and instructions. 

## Screenshots

![Home Screen](image.png)
![In use](image-1.png)

## Github Link
https://github.com/beepbopbyron/cs1635_final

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

The app currently uses TheMealDB's development key `1`. Internet access is required to fetch meals and recipe photos.

The Dinder logo includes a bundled spaghetti plate image from [Rawpixel](https://www.rawpixel.com/image/12160710/png-white-background).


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

## Run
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

