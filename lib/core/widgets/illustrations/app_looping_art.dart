import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a looping code-drawn illustration at [size]. It holds still for
/// "reduce motion" and in widget tests.
class AppLoopingArt extends StatefulWidget {
  const AppLoopingArt({
    super.key,
    required this.painter,
    required this.size,
    this.period = const Duration(seconds: 3),
  });

  final CustomPainter Function(Animation<double> loop) painter;
  final Size size;
  final Duration period;

  @override
  State<AppLoopingArt> createState() => _AppLoopingArtState();
}

class _AppLoopingArtState extends State<AppLoopingArt>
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
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(size: widget.size, painter: _painter),
    ),
  );
}
