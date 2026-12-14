import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

/// The onboarding backdrop: the calm page with the slow brand glow on top.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.page,
    child: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(height: 460, child: AppAmbientMotion()),
    ),
  );
}
