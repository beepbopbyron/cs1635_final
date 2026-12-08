import 'package:flutter/material.dart';

import '../../models/meal.dart';
import 'meal_card.dart';

/// Gives the meal card direct-manipulation feedback for left/right decisions.
/// Releasing before the decision threshold springs the card back to center.
class SwipeableMealCard extends StatefulWidget {
  const SwipeableMealCard({
    super.key,
    required this.meal,
    required this.onTap,
    required this.onPass,
    required this.onAccept,
    required this.onSwipeProgress,
  });

  final Meal meal;
  final VoidCallback onTap;
  final VoidCallback onPass;
  final VoidCallback onAccept;
  final ValueChanged<double> onSwipeProgress;

  @override
  State<SwipeableMealCard> createState() => _SwipeableMealCardState();
}

class _SwipeableMealCardState extends State<SwipeableMealCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settleController;
  Animation<Offset>? _settleAnimation;
  Offset _dragOffset = Offset.zero;
  double _cardWidth = 1;

  Offset get _visibleOffset => _settleAnimation?.value ?? _dragOffset;

  @override
  void initState() {
    super.initState();
    _settleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(_reportSettleProgress);
  }

  @override
  void dispose() {
    _settleController.removeListener(_reportSettleProgress);
    _settleController.dispose();
    super.dispose();
  }

  void _reportSettleProgress() {
    widget.onSwipeProgress(_progressFor(_visibleOffset.dx, _cardWidth));
  }

  void _startDrag() {
    final currentOffset = _visibleOffset;
    _settleController.stop();
    setState(() {
      _dragOffset = currentOffset;
      _settleAnimation = null;
    });
    widget.onSwipeProgress(_progressFor(currentOffset.dx, _cardWidth));
  }

  void _updateDrag(DragUpdateDetails details, double cardWidth) {
    setState(() => _dragOffset += details.delta);
    widget.onSwipeProgress(_progressFor(_dragOffset.dx, cardWidth));
  }

  double _progressFor(double dx, double cardWidth) => cardWidth <= 0
      ? 0
      : (dx / (cardWidth * .58)).clamp(-1.0, 1.0).toDouble();

  void _endDrag(double cardWidth) {
    const decisionFraction = .58;
    if (_dragOffset.dx.abs() < cardWidth * decisionFraction) {
      // A partial drag is not a decision. Ease the card back to its home spot.
      _animateTo(Offset.zero);
      return;
    }

    final accepted = _dragOffset.dx > 0;
    final exitX = (cardWidth + 100) * (accepted ? 1 : -1);
    final exitY = _dragOffset.dy + (_dragOffset.dx.abs() * .12);
    _animateTo(Offset(exitX, exitY), onComplete: () {
      if (accepted) {
        widget.onAccept();
      } else {
        widget.onPass();
      }
    });
  }

  void _animateTo(Offset target, {VoidCallback? onComplete}) {
    final start = _visibleOffset;
    _settleAnimation = Tween<Offset>(begin: start, end: target).animate(
      CurvedAnimation(parent: _settleController, curve: Curves.easeOutCubic),
    );
    _settleController.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted) return;
      setState(() {
        _dragOffset = Offset.zero;
        _settleAnimation = null;
      });
      widget.onSwipeProgress(0);
      onComplete?.call();
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          _cardWidth = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _startDrag(),
            onHorizontalDragUpdate: (details) =>
                _updateDrag(details, constraints.maxWidth),
            onHorizontalDragEnd: (_) => _endDrag(constraints.maxWidth),
            child: AnimatedBuilder(
              animation: _settleController,
              builder: (context, _) {
              final offset = _visibleOffset;
              final dragProgress = (offset.dx / (constraints.maxWidth * .42))
                  .clamp(-1.0, 1.0)
                  .toDouble();
              final rotation = dragProgress * .09;

              return Transform.translate(
                offset: offset,
                child: Transform.rotate(
                  angle: rotation,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MealCard(meal: widget.meal, onTap: widget.onTap),
                      if (dragProgress < -.08)
                        Positioned(
                          top: 22,
                          right: 20,
                          child: _DecisionStamp(
                            label: 'PASS',
                            color: const Color(0xFFE75B62),
                            opacity: -dragProgress,
                          ),
                        ),
                      if (dragProgress > .08)
                        Positioned(
                          top: 22,
                          left: 20,
                          child: _DecisionStamp(
                            label: 'ACCEPT',
                            color: const Color(0xFF2C9A71),
                            opacity: dragProgress,
                          ),
                        ),
                    ],
                  ),
                ),
              );
              },
            ),
          );
        },
      );
}

class _DecisionStamp extends StatelessWidget {
  const _DecisionStamp({
    required this.label,
    required this.color,
    required this.opacity,
  });

  final String label;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0).toDouble(),
          child: Transform.rotate(
            angle: label == 'ACCEPT' ? -.12 : .12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                border: Border.all(color: color, width: 3),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: .88),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
              ),
            ),
          ),
        ),
      );
}
