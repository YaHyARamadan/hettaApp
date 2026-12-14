import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The illustration standing on a soft round light, floating gently in.
class OnboardingStage extends StatelessWidget {
  const OnboardingStage({
    super.key,
    required this.illustration,
    this.scale = 1,
  });

  final String illustration;
  final double scale;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.35),
                AppColors.primary.withValues(alpha: 0.08),
                AppColors.primary.withValues(alpha: 0),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
      ),
      // Decorative: the title and subtitle already say what it shows.
      Transform.scale(
            scale: scale * 0.9,
            child: Image.asset(
              illustration,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          )
          .animate()
          .fadeIn(duration: 420.ms)
          .scale(
            begin: const Offset(0.92, 0.92),
            end: const Offset(1, 1),
            duration: 520.ms,
            curve: Curves.easeOutCubic,
          ),
    ],
  );
}
