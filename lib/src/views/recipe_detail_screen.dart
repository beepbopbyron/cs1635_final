import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../models/meal.dart';

void showRecipeDetails(BuildContext context, Meal meal) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss recipe details',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) =>
        RecipeDetailScreen(meal: meal),
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: .96, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
  );
}
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: ColoredBox(color: Colors.black.withValues(alpha: .34)),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 520,
                  maxHeight: screenSize.height * .88,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Material(
                      color: const Color(0xFFFDFCF8).withValues(alpha: .94),
                      child: Column(
                        children: [
                          _RecipePhoto(
                            meal: meal,
                            onClose: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                              children: [
                                Text(
                                  meal.name,
                                  style: Theme.of(context)
                                      .textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (meal.description.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    meal.description,
                                    style: Theme.of(context)
                                        .textTheme.bodyMedium
                                        ?.copyWith(color: Colors.black54),
                                  ),
                                ],
                                const SizedBox(height: 22),
                                Text('Ingredients',
                                    style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 8),
                                if (meal.ingredients.isEmpty)
                                  const Text('No ingredient list was provided.')
                                else
                                  for (final ingredient in meal.ingredients)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 5),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.only(top: 2),
                                            child: Icon(Icons.circle,
                                                size: 7, color: Color(0xFF376B59)),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(child: Text(ingredient)),
                                        ],
                                      ),
                                    ),
                                const SizedBox(height: 22),
                                Text('Method',
                                    style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 8),
                                Text(
                                  meal.instructions.isEmpty
                                      ? 'No instructions were provided.'
                                      : meal.instructions,
                                  style: const TextStyle(height: 1.55),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipePhoto extends StatelessWidget {
  const _RecipePhoto({required this.meal, required this.onClose});

  final Meal meal;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 230,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (meal.imageUrl.isNotEmpty)
              Image.network(
                meal.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _RecipePhotoPlaceholder(),
              )
            else
              const _RecipePhotoPlaceholder(),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x77000000)],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 72,
              bottom: 18,
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filledTonal(
                tooltip: 'Close recipe details',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      );
}

class _RecipePhotoPlaceholder extends StatelessWidget {
  const _RecipePhotoPlaceholder();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
          ),
        ),
        child: const Center(
          child: Icon(Icons.restaurant_rounded, size: 76, color: Colors.white),
        ),
      );
}
