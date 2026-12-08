/// A recipe card displayed by the planner.
///
/// This model intentionally contains data only. Parsing TheMealDB's JSON can
/// live in a data source mapper later, keeping API details out of the UI.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
  });

  final String id;
  final String name;
  final String description;
  final int durationMinutes;
  final String imageUrl;
  final List<String> ingredients;
  final String instructions;
}
