import 'package:final_project/src/data/meal_repository.dart';
import 'package:final_project/src/models/meal.dart';
import 'package:final_project/src/viewmodels/meal_planner_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('start loads a meal and denying it selects the next cached meal',
      () async {
    final repository = _FakeMealRepository(_meals);
    final viewModel = MealPlannerViewModel(mealRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.startPlanning();
    expect(viewModel.status, PlannerStatus.choosing);
    expect(viewModel.currentMeal?.id, '1');

    // Allow the best-effort background prefetch to fill its three-meal queue.
    while (repository.calls < 4) {
      await Future<void>.delayed(Duration.zero);
    }

    await viewModel.denyCurrentMeal();
    expect(viewModel.currentMeal?.id, '2');
    expect(viewModel.isFetchingNextMeal, isFalse);
  });
}

final _meals = List<Meal>.generate(
  5,
  (index) => Meal(
    id: '${index + 1}',
    name: 'Meal ${index + 1}',
    description: 'Test recipe',
    durationMinutes: 0,
    imageUrl: '',
    ingredients: const [],
    instructions: 'Cook the meal.',
  ),
);

class _FakeMealRepository implements MealRepository {
  _FakeMealRepository(this.meals);

  final List<Meal> meals;
  var _nextIndex = 0;
  int calls = 0;

  @override
  Future<Meal> fetchRandomMeal() async {
    calls++;
    if (_nextIndex >= meals.length) {
      throw StateError('Test meal list exhausted.');
    }
    return meals[_nextIndex++];
  }
}
