import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A short ink line at the bottom that fills once while the app gets
/// ready: calm, and tells the user something is happening.
class SplashProgress extends StatelessWidget {
  const SplashProgress({super.key, required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SizedBox(
      width: 72,
      height: 4,
      child: ColoredBox(
        color: AppColors.inkSolid.withValues(alpha: 0.15),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child:
              const SizedBox(
                    width: 72,
                    height: 4,
                    child: ColoredBox(color: AppColors.inkSolid),
                  )
                  .animate(delay: 300.ms)
                  .scaleX(
                    begin: 0,
                    end: 1,
                    alignment: AlignmentDirectional.centerStart.resolve(
                      Directionality.of(context),
                    ),
                    duration: duration - 300.ms,
                    curve: Curves.easeInOutCubic,
                  ),
        ),
      ),
    ),
  );
}
