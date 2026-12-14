import 'dart:math' as math;

import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's background: a night road seen from above. Lane dashes flow
/// toward the rider and soft yellow headlight glows drift across, painted
/// with plain gradients and lines (no blur), so it stays cheap.
class RoadMotionPainter extends CustomPainter {
  RoadMotionPainter(this.loop) : super(repaint: loop);

  final Animation<double> loop;

  static const List<double> _lanes = [0.18, 0.5, 0.82];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double t = loop.value;

    // Headlight glows.
    for (int i = 0; i < 3; i++) {
      final double phase = t * 2 * math.pi + i * 2.1;
      final Offset center = Offset(
        size.width * (0.2 + 0.6 * (0.5 + 0.5 * math.sin(phase))),
        size.height * (0.15 + 0.3 * i + 0.05 * math.cos(phase)),
      );
      final double radius = size.width * 0.55;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.10),
              AppColors.primary.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    // Lane dashes, moving down, tilted for depth.
    const double dash = 46;
    const double gap = 54;
    final double shift = t * (dash + gap) * 3;
    for (final double lane in _lanes) {
      final Paint paint = Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = AppColors.primary.withValues(alpha: 0.13);
      for (
        double y = -dash - gap + shift % (dash + gap);
        y < size.height;
        y += dash + gap
      ) {
        final double x = size.width * lane + (y / size.height - 0.5) * 24;
        canvas.drawLine(Offset(x, y), Offset(x + 2, y + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(RoadMotionPainter oldDelegate) => oldDelegate.loop != loop;
}
