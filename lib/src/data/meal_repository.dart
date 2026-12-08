import '../models/meal.dart';

abstract interface class MealRepository {
  Future<Meal> fetchRandomMeal();
}
