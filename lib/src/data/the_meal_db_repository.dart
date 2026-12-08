import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import 'meal_repository.dart';


class TheMealDbRepository implements MealRepository {
  TheMealDbRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final _randomMealUri = Uri.parse(
    'https://www.themealdb.com/api/json/v1/1/random.php',
  );

  @override
  Future<Meal> fetchRandomMeal() async {
    final response = await _client
        .get(_randomMealUri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MealDbException('TheMealDB returned HTTP ${response.statusCode}.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const MealDbException('TheMealDB returned invalid JSON.');
    }
    if (decoded is! Map<String, dynamic> || decoded['meals'] is! List) {
      throw const MealDbException('TheMealDB response did not contain meals.');
    }

    final meals = decoded['meals'] as List;
    if (meals.isEmpty || meals.first is! Map<String, dynamic>) {
      throw const MealDbException('TheMealDB did not return a random meal.');
    }
    return _mealFromJson(meals.first as Map<String, dynamic>);
  }

  Meal _mealFromJson(Map<String, dynamic> json) {
    final id = json['idMeal'] as String?;
    final name = json['strMeal'] as String?;
    final instructions = json['strInstructions'] as String?;
    if (id == null || name == null || instructions == null) {
      throw const MealDbException('TheMealDB meal is missing recipe details.');
    }

    final ingredients = <String>[];
    for (var index = 1; index <= 20; index++) {
      final ingredient = (json['strIngredient$index'] as String? ?? '').trim();
      final measure = (json['strMeasure$index'] as String? ?? '').trim();
      if (ingredient.isEmpty) continue;
      ingredients.add(measure.isEmpty ? ingredient : '$measure $ingredient');
    }

    final category = (json['strCategory'] as String? ?? '').trim();
    final area = (json['strArea'] as String? ?? '').trim();
    final sourceDescription = [category, area]
        .where((value) => value.isNotEmpty)
        .join(' - ');
    final imageUrl = (json['strMealThumb'] as String? ?? '').trim();

    return Meal(
      id: id,
      name: name,
      description: sourceDescription.isEmpty
          ? 'A recipe from TheMealDB.'
          : sourceDescription,
      // The API does not provide prep or cook time, so zero means "not given".
      durationMinutes: 0,
      imageUrl: imageUrl,
      ingredients: List.unmodifiable(ingredients),
      instructions: instructions.trim(),
    );
  }
}

class MealDbException implements Exception {
  const MealDbException(this.message);
  final String message;

  @override
  String toString() => message;
}
