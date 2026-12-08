import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../data/meal_repository.dart';
import '../models/meal.dart';

/// Screen state for the one-at-a-time random recipe discovery flow.
enum PlannerStatus { welcome, loading, choosing, accepted, error }

/// Owns the random meal requests and swipe flow without depending on widgets.
class MealPlannerViewModel extends ChangeNotifier {
  MealPlannerViewModel({required MealRepository mealRepository})
      : _mealRepository = mealRepository;

  final MealRepository _mealRepository;

  // Keep a few candidates ready so a left swipe usually feels immediate.
  // The current meal is kept separate from this queue while the user views it.
  static const _targetQueuedMeals = 3;
  final List<Meal> _queuedMeals = [];
  bool _isPrefetching = false;

  PlannerStatus _status = PlannerStatus.welcome;
  PlannerStatus get status => _status;

  Meal? _currentMeal;
  Meal? get currentMeal => _currentMeal;

  bool _isFetchingNextMeal = false;
  bool get isFetchingNextMeal => _isFetchingNextMeal;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Start browsing with a random recipe from TheMealDB.
  Future<void> startPlanning() async {
    _status = PlannerStatus.loading;
    _errorMessage = null;
    _currentMeal = null;
    _isFetchingNextMeal = false;
    notifyListeners();

    try {
      _currentMeal = await _mealRepository.fetchRandomMeal();
      _status = PlannerStatus.choosing;
      notifyListeners();
      _prefetchMeals();
    } catch (error) {
      _status = PlannerStatus.error;
      _errorMessage =
          'Could not load a random meal. Check your connection and retry.\n\nDetails: $error';
    }
    notifyListeners();
  }

  /// A left swipe requests a new random recipe and keeps the current one if
  /// the request fails, so the user can retry without losing the card.
  Future<void> denyCurrentMeal() async {
    if (_currentMeal == null || _isFetchingNextMeal) return;
    _isFetchingNextMeal = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final hasCachedMeal = _queuedMeals.isNotEmpty;
      final nextMeal = hasCachedMeal
          ? _queuedMeals.removeAt(0)
          : await _mealRepository.fetchRandomMeal();

      // Only on-demand meals need warming; queued images are already cached.
      if (!hasCachedMeal) await _warmMealImage(nextMeal);
      _currentMeal = nextMeal;
      notifyListeners();
      _prefetchMeals();
    } catch (error) {
      _errorMessage = 'Could not get another meal. Swipe left to try again.\n$error';
    } finally {
      _isFetchingNextMeal = false;
      notifyListeners();
    }
  }

  /// A right swipe accepts the current recipe and ends random browsing.
  void acceptCurrentMeal() {
    if (_currentMeal == null || _isFetchingNextMeal) return;
    _status = PlannerStatus.accepted;
    notifyListeners();
  }

  /// Return to the welcome view without restarting the app process.
  void reset() {
    _currentMeal = null;
    _errorMessage = null;
    _isFetchingNextMeal = false;
    _queuedMeals.clear();
    _status = PlannerStatus.welcome;
    notifyListeners();
  }

  /// Fill the small cache in the background without blocking the visible card.
  /// A single worker avoids overlapping prefetch loops after rapid swipes.
  Future<void> _prefetchMeals() async {
    if (_isPrefetching || _status != PlannerStatus.choosing) return;
    _isPrefetching = true;
    try {
      while (_queuedMeals.length < _targetQueuedMeals &&
          _status == PlannerStatus.choosing) {
        final nextMeal = await _mealRepository.fetchRandomMeal();
        if (_status != PlannerStatus.choosing) break;

        // Random endpoints can return the same recipe twice in a row.
        final alreadyQueued = _queuedMeals.any((meal) => meal.id == nextMeal.id);
        if (!alreadyQueued && nextMeal.id != _currentMeal?.id) {
          // Resolve the image into Flutter's shared ImageCache before putting
          // this meal in the swipe queue. MealCard uses the same NetworkImage
          // URL, so it can paint the cached image as soon as the swipe lands.
          await _warmMealImage(nextMeal);
          _queuedMeals.add(nextMeal);
        }
      }
    } catch (_) {
      // Prefetch is best-effort. A later swipe can still fetch on demand.
    } finally {
      _isPrefetching = false;
    }
  }

  Future<void> _warmMealImage(Meal meal) async {
    if (meal.imageUrl.isEmpty) return;

    final stream = NetworkImage(meal.imageUrl).resolve(ImageConfiguration.empty);
    final completer = Completer<void>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (image, synchronousCall) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete();
      },
      onError: (Object error, StackTrace? stackTrace) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete();
      },
    );
    stream.addListener(listener);
    await completer.future;
  }
}
