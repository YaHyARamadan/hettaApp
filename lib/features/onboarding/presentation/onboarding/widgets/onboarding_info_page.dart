import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_underline.dart';
import 'package:material_ui/material_ui.dart';

/// An onboarding page: the title with its underline and the subtitle, above
/// an illustration that takes whatever room is left.
class OnboardingInfoPage extends StatelessWidget {
  const OnboardingInfoPage({
    super.key,
    required this.illustration,
    required this.title,
    required this.subtitle,
    this.backgroundIllustration,
    this.backgroundOpacity = 0.5,
    this.backgroundScale = 1,
    this.illustrationScale = 1,
  });

  /// Asset path of the illustration.
  final String illustration;
  final String title;
  final String subtitle;
  final String? backgroundIllustration;
  final double backgroundOpacity;
  final double backgroundScale;
  final double illustrationScale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.display.copyWith(
              fontSize: 36,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const OnboardingUnderline(),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              height: 1.6,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(height: 16),
          // Decorative: the title and subtitle already say what it shows.
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                if (backgroundIllustration != null)
                  Transform.scale(
                    scale: backgroundScale,
                    child: Opacity(
                      opacity: backgroundOpacity,
                      child: Image.asset(
                        backgroundIllustration!,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                Transform.scale(
                  scale: illustrationScale,
                  child: Image.asset(
                    illustration,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
