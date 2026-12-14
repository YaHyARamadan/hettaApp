import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Paints [painter] over and over, one loop every [period], behind the
/// content. Stops for "reduce motion" and in widget tests (the same switch
/// as [AppAmbientMotion]).
class AppLoopingPaint extends StatefulWidget {
  const AppLoopingPaint({
    super.key,
    required this.painter,
    this.period = const Duration(seconds: 12),
  });

  /// Builds the painter for the loop's animation (0 to 1).
  final CustomPainter Function(Animation<double> loop) painter;
  final Duration period;

  @override
  State<AppLoopingPaint> createState() => _AppLoopingPaintState();
}

class _AppLoopingPaintState extends State<AppLoopingPaint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  late final CustomPainter _painter = widget.painter(_loop);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool still =
        !AppAmbientMotion.enabled || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(painter: _painter, size: Size.infinite),
      ),
    ),
  );
}
