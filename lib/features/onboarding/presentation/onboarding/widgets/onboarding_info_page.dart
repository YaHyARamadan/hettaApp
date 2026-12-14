import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_stage.dart';
import 'package:material_ui/material_ui.dart';

/// An onboarding page: the illustration on its soft stage, then the title
/// and the subtitle under it.
class OnboardingInfoPage extends StatelessWidget {
  const OnboardingInfoPage({
    super.key,
    required this.illustration,
    required this.title,
    required this.subtitle,
    this.illustrationScale = 1,
  });

  /// Asset path of the illustration.
  final String illustration;
  final String title;
  final String subtitle;
  final double illustrationScale;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: Column(
      children: [
        Expanded(
          child: OnboardingStage(
            illustration: illustration,
            scale: illustrationScale,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.display.copyWith(color: AppColors.ink900),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            fontSize: 15,
            height: 1.6,
            color: AppColors.ink500,
          ),
        ),
      ],
    ),
  );
}
