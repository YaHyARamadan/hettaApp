import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The admin's header band: slow ribbons of light over the navy, like an
/// aurora. Calm enough to sit behind numbers.
class AuroraMotionPainter extends CustomPainter {
  AuroraMotionPainter(this.loop, {required this.tint}) : super(repaint: loop);

  final Animation<double> loop;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double t = loop.value * 2 * math.pi;
    for (int i = 0; i < 3; i++) {
      final double base = size.height * (0.25 + 0.25 * i);
      final Path path = Path()..moveTo(0, base);
      for (int s = 0; s <= 24; s++) {
        final double x = size.width * s / 24;
        final double y =
            base +
            math.sin(x / size.width * 2 * math.pi * (1 + i * 0.4) + t + i) *
                (18 + 6 * i);
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, base + 80)
        ..lineTo(0, base + 80)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tint.withValues(alpha: 0.22 - i * 0.05),
              tint.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, base - 30, size.width, 110)),
      );
    }
  }

  @override
  bool shouldRepaint(AuroraMotionPainter oldDelegate) =>
      oldDelegate.loop != loop || oldDelegate.tint != tint;
}
