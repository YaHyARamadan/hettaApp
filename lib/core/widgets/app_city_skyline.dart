import 'dart:math' as math;

import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

const String _skylineAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';

/// Alexandria's skyline, the brand's signature: the library, the citadel,
/// the lighthouse and the corniche. It drifts and breathes slowly at the
/// bottom of a page, faint enough to sit behind content in both looks.
class AppCitySkyline extends StatefulWidget {
  const AppCitySkyline({super.key, this.opacity});

  /// Overrides the default faintness (0.14 light, 0.10 dark).
  final double? opacity;

  @override
  State<AppCitySkyline> createState() => _AppCitySkylineState();
}

class _AppCitySkylineState extends State<AppCitySkyline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  );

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
  Widget build(BuildContext context) {
    final double base = widget.opacity ?? (AppColors.isDark ? 0.10 : 0.14);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _loop,
            builder: (context, child) {
              final double t = _loop.value * 2 * math.pi;
              return Opacity(
                opacity: base * (0.85 + 0.15 * math.sin(t)),
                child: Transform.translate(
                  offset: Offset(10 * math.sin(t), 2 * math.cos(t * 2)),
                  child: Transform.scale(scale: 1.06, child: child),
                ),
              );
            },
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xFF000000)],
                stops: [0, 0.45],
              ).createShader(rect),
              child: Image.asset(
                _skylineAsset,
                fit: BoxFit.fitWidth,
                alignment: Alignment.bottomCenter,
                excludeFromSemantics: true,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
