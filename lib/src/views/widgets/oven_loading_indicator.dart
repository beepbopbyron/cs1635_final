import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A transparent, cartoon oven that gently shakes while a meal is loading.
class OvenLoadingIndicator extends StatefulWidget {
  const OvenLoadingIndicator({super.key});

  @override
  State<OvenLoadingIndicator> createState() => _OvenLoadingIndicatorState();
}

class _OvenLoadingIndicatorState extends State<OvenLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final shake = math.sin(_controller.value * math.pi * 2) * 3;
          return Transform.translate(
            offset: Offset(shake, 0),
            child: CustomPaint(
              size: const Size(180, 170),
              painter: const _OvenPainter(),
            ),
          );
        },
      );
}

class _OvenPainter extends CustomPainter {
  const _OvenPainter();

  static const _outline = Color(0xFF55463C);
  static const _body = Color(0xFFF3C878);
  static const _darkBody = Color(0xFFE8AF55);
  static const _window = Color(0xFF68483A);
  static const _glow = Color(0xFFFFA044);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 180, size.height / 170).toDouble();
    canvas.save();
    canvas.translate((size.width - 180 * scale) / 2, (size.height - 170 * scale) / 2);
    canvas.scale(scale);

    final outline = Paint()..color = _outline;
    final bodyPaint = Paint()..color = _body;

    // A few escaping heat squiggles make it feel like something is cooking.
    final steamPaint = Paint()
      ..color = _glow.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final x in [62.0, 90.0, 118.0]) {
      final steam = Path()
        ..moveTo(x, 34)
        ..cubicTo(x - 8, 25, x + 8, 18, x, 9);
      canvas.drawPath(steam, steamPaint);
    }

    // Rounded oven body, with a dark outline for the friendly cartoon look.
    final shell = RRect.fromRectAndRadius(
      const Rect.fromLTWH(30, 40, 120, 103),
      const Radius.circular(20),
    );
    canvas.drawRRect(shell, outline);
    canvas.drawRRect(
      shell.deflate(4),
      bodyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(40, 48, 100, 18),
        const Radius.circular(8),
      ),
      Paint()..color = _darkBody,
    );

    // Knobs and status light across the control strip.
    for (final x in [57.0, 90.0, 123.0]) {
      canvas.drawCircle(Offset(x, 57), 5.5, outline);
      canvas.drawCircle(Offset(x, 57), 2, Paint()..color = Colors.white70);
    }
    canvas.drawCircle(const Offset(133, 57), 2.4, Paint()..color = _glow);

    // The oven window glows warmly, with a baking tray and a little food.
    final window = RRect.fromRectAndRadius(
      const Rect.fromLTWH(48, 74, 84, 55),
      const Radius.circular(12),
    );
    canvas.drawRRect(window, outline);
    canvas.drawRRect(
      window.deflate(4),
      Paint()..color = _window,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(54, 80, 72, 42),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF9A5D38),
    );
    canvas.drawLine(
      const Offset(58, 111),
      const Offset(122, 111),
      Paint()
        ..color = const Color(0xFFFFD88C)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      const Rect.fromLTWH(75, 95, 30, 13),
      Paint()..color = const Color(0xFFFFD36F),
    );
    canvas.drawCircle(const Offset(85, 100), 2, Paint()..color = _glow);
    canvas.drawCircle(const Offset(96, 102), 2, Paint()..color = _glow);

    // Feet finish the silhouette; the surrounding canvas stays transparent.
    final footPaint = Paint()
      ..color = _outline
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(53, 143), const Offset(48, 151), footPaint);
    canvas.drawLine(const Offset(127, 143), const Offset(132, 151), footPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OvenPainter oldDelegate) => false;
}
