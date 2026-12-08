import 'package:final_project/src/data/meal_repository.dart';
import 'package:final_project/src/models/meal.dart';
import 'package:final_project/src/viewmodels/meal_planner_view_model.dart';
import 'package:final_project/src/views/meal_planner_screen.dart';
import 'package:final_project/src/views/widgets/swipeable_meal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('welcome screen shows Dinder branding and start action',
      (tester) async {
    await tester.pumpWidget(_testApp(_FakeMealRepository(_sampleMeals)));

    expect(find.text('inder'), findsOneWidget);
    expect(find.text('Find your next\nfavorite meal.'), findsOneWidget);
    expect(find.text('Find a random meal'), findsOneWidget);
  });

  testWidgets('start action loads and displays a recipe', (tester) async {
    await tester.pumpWidget(_testApp(_FakeMealRepository(_sampleMeals)));

    await tester.tap(find.text('Find a random meal'));
    await tester.pumpAndSettle();

    expect(find.text('Meal 1'), findsOneWidget);
    expect(find.text('Swipe right to accept - left for another random meal'),
        findsOneWidget);
  });

  testWidgets('swiping left advances to the next cached recipe',
      (tester) async {
    await tester.pumpWidget(_testApp(_FakeMealRepository(_sampleMeals)));
    await tester.tap(find.text('Find a random meal'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SwipeableMealCard), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Meal 2'), findsOneWidget);
  });
}

Widget _testApp(MealRepository repository) => ChangeNotifierProvider(
      create: (_) => MealPlannerViewModel(mealRepository: repository),
      child: const MaterialApp(home: MealPlannerScreen()),
    );

final _sampleMeals = List<Meal>.generate(
  5,
  (index) => Meal(
    id: '${index + 1}',
    name: 'Meal ${index + 1}',
    description: 'Test recipe',
    durationMinutes: 0,
    imageUrl: '',
    ingredients: const ['1 cup test ingredient'],
    instructions: 'Cook the test ingredient.',
  ),
);

class _FakeMealRepository implements MealRepository {
  _FakeMealRepository(this.meals);

  final List<Meal> meals;
  var _nextIndex = 0;

  @override
  Future<Meal> fetchRandomMeal() async {
    if (_nextIndex >= meals.length) {
      throw StateError('Test meal list exhausted.');
    }
    return meals[_nextIndex++];
  }
}
