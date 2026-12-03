import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Soft light blobs drifting slowly behind a screen, so the yellow pages
/// feel alive. Stops when the system asks for reduced motion.
class AppAmbientMotion extends StatefulWidget {
  const AppAmbientMotion({super.key});

  /// Off in widget tests (see `test/flutter_test_config.dart`): an endless
  /// animation would keep `pumpAndSettle` from ever settling.
  static bool enabled = true;

  @override
  State<AppAmbientMotion> createState() => _AppAmbientMotionState();
}

class _AppAmbientMotionState extends State<AppAmbientMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool still =
        !AppAmbientMotion.enabled || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: AmbientBlobsPainter(_controller),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

/// Paints the drifting blobs for the animation value of [progress].
class AmbientBlobsPainter extends CustomPainter {
  AmbientBlobsPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  // Each blob: start x and y (0..1 of the size), radius (of the width),
  // drift and phase, and how white it is.
  static const List<(double, double, double, double, double, double)> _blobs =
      [
        (0.15, 0.12, 0.32, 0.06, 0.0, 0.22),
        (0.85, 0.28, 0.26, 0.08, 1.7, 0.16),
        (0.30, 0.62, 0.38, 0.05, 3.1, 0.14),
        (0.80, 0.82, 0.30, 0.07, 4.4, 0.18),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value * 2 * math.pi;
    for (final (x, y, r, drift, phase, alpha) in _blobs) {
      final Offset center = Offset(
        (x + drift * math.sin(t + phase)) * size.width,
        (y + drift * math.cos(t * 0.8 + phase)) * size.height,
      );
      final double radius = r * size.width;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(AmbientBlobsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
