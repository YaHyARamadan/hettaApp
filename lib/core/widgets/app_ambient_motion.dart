import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A slow brand glow behind a screen. Stops when the system asks for
/// reduced motion.
///
/// It is drawn with plain gradients and paths, never a blur filter, so it
/// costs almost nothing on any phone (the old blurred blobs froze slower
/// GPUs, most of all on the tabs that keep several pages alive).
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
    duration: const Duration(seconds: 18),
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
          painter: GlowMotionPainter(_controller),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

/// Two soft brand lights high on the page drift slowly, like light through
/// a window. Low contrast on purpose: it gives depth without noise.
class GlowMotionPainter extends CustomPainter {
  GlowMotionPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  // Each light: x and y (0..1), radius (of the width), drift, phase, color.
  static const List<(double, double, double, double, double, Color)> _lights = [
    (0.15, 0.02, 0.85, 0.06, 0.0, Color(0x40FFC107)),
    (0.90, 0.10, 0.70, 0.07, 2.4, Color(0x26FF8A3D)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double t = progress.value * 2 * math.pi;
    for (final (x, y, r, drift, phase, color) in _lights) {
      final Offset center = Offset(
        (x + drift * math.sin(t + phase)) * size.width,
        (y + drift * math.cos(t + phase)) * size.width,
      );
      final double radius = r * size.width;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(GlowMotionPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
