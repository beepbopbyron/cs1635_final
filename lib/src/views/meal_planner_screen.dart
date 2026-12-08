import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/meal_planner_view_model.dart';
import 'recipe_detail_screen.dart';
import 'widgets/oven_loading_indicator.dart';
import 'widgets/swipeable_meal_card.dart';

/// Root view binds the ViewModel's immutable-to-the-view getters to screens.
/// Commands stay explicit and all business decisions stay in the ViewModel.
class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<MealPlannerViewModel>(
        builder: (context, vm, _) {
          void openCurrentRecipe() {
            final meal = vm.currentMeal;
            if (meal != null) showRecipeDetails(context, meal);
          }

          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: vm.status == PlannerStatus.welcome
                  ? null
                  : const _DinderWordmark(compact: true),
              actions: [
                if (vm.status != PlannerStatus.welcome &&
                    vm.status != PlannerStatus.loading)
                  IconButton(
                    tooltip: 'Start over',
                    onPressed: vm.reset,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
            body: SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: switch (vm.status) {
                  PlannerStatus.welcome => _WelcomeView(
                      key: const ValueKey('welcome'), onStart: vm.startPlanning),
                  PlannerStatus.loading =>
                    const _LoadingView(key: ValueKey('loading')),
                  PlannerStatus.choosing => _ChoosingView(
                      key: const ValueKey('choosing'),
                      onOpenRecipe: openCurrentRecipe,
                    ),
                  PlannerStatus.accepted => _AcceptedView(
                      key: const ValueKey('accepted'),
                      onOpenRecipe: openCurrentRecipe,
                    ),
                  PlannerStatus.error => _ErrorView(
                      key: const ValueKey('error'),
                      message: vm.errorMessage ?? 'Something went wrong.',
                      onRetry: vm.startPlanning,
                    ),
                },
              ),
            ),
          );
        },
      );
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _DinderWordmark(),
              const SizedBox(height: 28),
              Text('Find your next\nfavorite meal.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      )),
              const SizedBox(height: 12),
              Text('Swipe through random recipes from TheMealDB until you find a meal you love.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.black54,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Find a random meal'),
              ),
            ],
          ),
        ),
      );
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: OvenLoadingIndicator(),
      );
}

class _ChoosingView extends StatefulWidget {
  const _ChoosingView({super.key, required this.onOpenRecipe});
  final VoidCallback onOpenRecipe;

  @override
  State<_ChoosingView> createState() => _ChoosingViewState();
}

class _ChoosingViewState extends State<_ChoosingView> {
  double _swipeProgress = 0;

  void _setSwipeProgress(double progress) {
    if (!mounted || (progress - _swipeProgress).abs() < .01) return;
    setState(() => _swipeProgress = progress);
  }

  Color get _backgroundColor {
    const neutral = Color(0xFFF7F5EF);
    const passColor = Color(0xFFE57373);
    const acceptColor = Color(0xFF66BB8A);
    final directionColor = _swipeProgress < 0 ? passColor : acceptColor;
    // Limit the tint to 24% so it signals direction without competing with
    // the recipe photo.
    return Color.lerp(
      neutral,
      directionColor,
      (_swipeProgress.abs() * .24).clamp(0.0, .24).toDouble(),
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MealPlannerViewModel>();
    final meal = vm.currentMeal;
    if (meal == null) return const SizedBox.shrink();

    return AnimatedContainer(
      key: const ValueKey('choosing-content'),
      duration: const Duration(milliseconds: 70),
      color: _backgroundColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Give the card a portrait-like shape on wide desktop windows,
                  // while allowing it to shrink to the available phone height.
                  var cardWidth = constraints.maxWidth;
                  if (cardWidth > 420) cardWidth = 420;
                  final heightLimitedWidth = constraints.maxHeight * .9;
                  if (cardWidth > heightLimitedWidth) {
                    cardWidth = heightLimitedWidth;
                  }

                  return Center(
                    child: SizedBox(
                      width: cardWidth,
                      height: constraints.maxHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SwipeableMealCard(
                            key: ValueKey(meal.id),
                            meal: meal,
                            onTap: widget.onOpenRecipe,
                            onPass: context
                                .read<MealPlannerViewModel>()
                                .denyCurrentMeal,
                            onAccept: context
                                .read<MealPlannerViewModel>()
                                .acceptCurrentMeal,
                            onSwipeProgress: _setSwipeProgress,
                          ),
                          if (vm.isFetchingNextMeal)
                            const Center(child: CircularProgressIndicator()),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 5),
            Center(
              child: Text(
                vm.isFetchingNextMeal
                    ? 'Finding another random meal...'
                    : 'Swipe right to accept - left for another random meal',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.black54,
                    ),
              ),
            ),
            const SizedBox(height: 7),
            if (vm.errorMessage != null)
              Text(vm.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}

class _AcceptedView extends StatelessWidget {
  const _AcceptedView({super.key, required this.onOpenRecipe});

  final VoidCallback onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealPlannerViewModel>().currentMeal;
    if (meal == null) return const SizedBox.shrink();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Icon(Icons.favorite_rounded, size: 42, color: Color(0xFF376B59)),
              const SizedBox(height: 10),
              Text('It’s a match!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
              const SizedBox(height: 6),
              Text(meal.name, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onOpenRecipe,
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('View recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.restaurant_menu_rounded, size: 54),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
}

/// Shared brand lockup: the plate shaped like a D leads into the word "inder".
class _DinderWordmark extends StatelessWidget {
  const _DinderWordmark({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textStyle = compact
        ? Theme.of(context).textTheme.headlineSmall
        : Theme.of(context).textTheme.displaySmall;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: compact ? 32 : 82,
          height: compact ? 36 : 92,
          child: const _DPlateMark(),
        ),
        const SizedBox(width: 2),
        Text(
          'inder',
          style: textStyle?.copyWith(
            color: const Color(0xFF376B59),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

/// The D is shaped as a plate itself; a real overhead pasta photo fills its
/// interior, while the white rim and green edge preserve the letter shape.
class _DPlateMark extends StatelessWidget {
  const _DPlateMark();

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          ClipPath(
            clipper: _DPlateFoodClipper(),
            child: Image.asset(
              'lib/src/views/widgets/spaghetti_plate.png',
              fit: BoxFit.cover,
              alignment: const Alignment(-.15, 0),
            ),
          ),
          const CustomPaint(painter: _DPlateRimPainter()),
        ],
      );
}

Path _dPlatePath(Size size, {double inset = 0}) {
  final width = size.width;
  final height = size.height;
  final left = width * .12 + inset;
  final top = height * .08 + inset;
  final bottom = height * .92 - inset;
  final right = width * .96 - inset;
  final middle = (top + bottom) / 2;
  return Path()
    ..moveTo(left, top)
    ..lineTo(width * .40, top)
    ..cubicTo(width * .83, top, right, height * .27, right, middle)
    ..cubicTo(right, height * .73, width * .83, bottom, width * .40, bottom)
    ..lineTo(left, bottom)
    ..close();
}

class _DPlateFoodClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _dPlatePath(size, inset: size.shortestSide * .16);

  @override
  bool shouldReclip(covariant _DPlateFoodClipper oldClipper) => false;
}

class _DPlateRimPainter extends CustomPainter {
  const _DPlateRimPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _dPlatePath(size, inset: size.shortestSide * .06);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF376B59)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * .15
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * .075
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DPlateRimPainter oldDelegate) => false;
}

