import 'dart:math' as math;

import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The onboarding backdrop: three rounded triangles in [AppColors.primaryDeep]
/// that hug the screen edges.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: CustomPaint(painter: _OnboardingBackgroundPainter()),
    );
  }
}

class _OnboardingBackgroundPainter extends CustomPainter {
  const _OnboardingBackgroundPainter();

  /// Triangle corners as fractions of the screen width and height, measured
  /// on the mockup. Some sit just off-screen so only part of their rounded
  /// corners shows.
  static const List<List<Offset>> _triangles = [
    // Left edge, middle: points right.
    [Offset(-0.012, 0.246), Offset(-0.012, 0.395), Offset(0.213, 0.325)],
    // Left edge, lower: points right.
    [Offset(-0.008, 0.695), Offset(-0.008, 0.79), Offset(0.145, 0.727)],
    // Right edge, bottom: points left.
    [Offset(0.992, 0.774), Offset(1.004, 0.898), Offset(0.819, 0.859)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = AppColors.primaryDeep;
    final double radius = size.width * 0.03;
    for (final List<Offset> triangle in _triangles) {
      final List<Offset> corners = [
        for (final Offset corner in triangle)
          Offset(corner.dx * size.width, corner.dy * size.height),
      ];
      canvas.drawPath(_roundedPolygon(corners, radius), paint);
    }
  }

  @override
  bool shouldRepaint(_OnboardingBackgroundPainter oldDelegate) => false;

  /// The polygon with every corner rounded to [radius], or less where an
  /// edge is too short to hold it.
  Path _roundedPolygon(List<Offset> corners, double radius) {
    final Path path = Path();
    for (int i = 0; i < corners.length; i++) {
      final Offset corner = corners[i];
      final Offset toPrevious =
          corners[(i + corners.length - 1) % corners.length] - corner;
      final Offset toNext = corners[(i + 1) % corners.length] - corner;
      final double cosine =
          (toPrevious.dx * toNext.dx + toPrevious.dy * toNext.dy) /
          (toPrevious.distance * toNext.distance);
      final double angle = math.acos(cosine.clamp(-1.0, 1.0));
      // How far from the corner its curve meets each of the two edges.
      final double setback = math.min(
        radius / math.tan(angle / 2),
        math.min(toPrevious.distance, toNext.distance) / 2,
      );
      final Offset enter =
          corner + toPrevious * (setback / toPrevious.distance);
      final Offset exit = corner + toNext * (setback / toNext.distance);
      if (i == 0) {
        path.moveTo(enter.dx, enter.dy);
      } else {
        path.lineTo(enter.dx, enter.dy);
      }
      path.quadraticBezierTo(corner.dx, corner.dy, exit.dx, exit.dy);
    }
    return path..close();
  }
}
