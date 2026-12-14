import 'dart:math' as math;

import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A Hetta rider on a scooter, drawn in code so it stays sharp at any size
/// and follows the light or dark look. [progress] (0..1, looping) spins the
/// wheels, bobs the rider and streams the speed lines.
class ScooterPainter extends CustomPainter {
  ScooterPainter(this.progress, {this.facingStart = false})
    : super(repaint: progress);

  final Animation<double> progress;

  /// Mirrors the drawing so the scooter rides toward the reading start.
  final bool facingStart;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double t = progress.value;
    final double u = size.width / 200; // design grid: 200 x 120
    canvas.save();
    if (facingStart) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.scale(u, u);

    final Color ink = AppColors.inkSolid;
    final Color yellow = AppColors.primary;
    final Paint fill = Paint()..isAntiAlias = true;
    final double bob = math.sin(t * 2 * math.pi * 4) * 1.6;

    // Speed lines behind.
    final Paint lines = Paint()
      ..color = AppColors.ink300
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final double phase = (t * 3 + i / 3) % 1;
      final double y = 52.0 + i * 14;
      final double x = 30 - phase * 30;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 18 * (1 - phase), y),
        lines..color = AppColors.ink300.withValues(alpha: 1 - phase),
      );
    }

    // Ground shadow.
    canvas.drawOval(
      const Rect.fromLTWH(44, 108, 130, 8),
      fill..color = AppColors.shadow,
    );

    canvas.save();
    canvas.translate(0, bob);

    // Delivery box with the brand mark.
    final RRect box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(48, 34, 40, 34),
      const Radius.circular(6),
    );
    canvas.drawRRect(box, fill..color = yellow);
    canvas.drawRRect(
      box.deflate(5),
      fill..color = yellow.withValues(alpha: 0.6),
    );
    final TextPainter mark = TextPainter(
      text: TextSpan(
        text: 'H',
        style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    mark.paint(canvas, Offset(68 - mark.width / 2, 51 - mark.height / 2));

    // Body of the scooter.
    final Path body = Path()
      ..moveTo(56, 92)
      ..quadraticBezierTo(60, 74, 90, 74)
      ..lineTo(132, 74)
      ..quadraticBezierTo(142, 74, 146, 62)
      ..lineTo(152, 44)
      ..lineTo(160, 46)
      ..lineTo(156, 70)
      ..quadraticBezierTo(170, 80, 168, 96)
      ..lineTo(56, 96)
      ..close();
    canvas.drawPath(body, fill..color = ink);
    // Seat.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(86, 66, 34, 8),
        const Radius.circular(4),
      ),
      fill..color = AppColors.ink700,
    );
    // Handlebar and headlight.
    canvas.drawLine(
      const Offset(150, 44),
      const Offset(162, 40),
      Paint()
        ..color = ink
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(164, 60), 4, fill..color = yellow);

    // Rider.
    final Paint rider = Paint()..color = ink;
    final Path torso = Path()
      ..moveTo(100, 66)
      ..quadraticBezierTo(104, 40, 122, 36)
      ..lineTo(130, 40)
      ..quadraticBezierTo(120, 50, 118, 66)
      ..close();
    canvas.drawPath(torso, rider);
    canvas.drawLine(
      const Offset(124, 42),
      const Offset(150, 44),
      Paint()
        ..color = ink
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    // Helmet with visor.
    canvas.drawCircle(const Offset(126, 26), 12, fill..color = yellow);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(126, 26), radius: 12),
      -0.6,
      1.4,
      false,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.restore();

    // Wheels spin under the bob.
    for (final Offset c in const [Offset(70, 100), Offset(154, 100)]) {
      canvas.drawCircle(c, 14, fill..color = ink);
      canvas.drawCircle(c, 6, fill..color = AppColors.ink300);
      final Paint spoke = Paint()
        ..color = AppColors.ink100
        ..strokeWidth = 2;
      for (int k = 0; k < 3; k++) {
        final double a = t * 2 * math.pi * 6 + k * math.pi / 3 * 2;
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * 3,
          c + Offset(math.cos(a), math.sin(a)) * 11,
          spoke,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ScooterPainter oldDelegate) =>
      oldDelegate.facingStart != facingStart;
}
