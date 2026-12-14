import 'package:hetta/core/widgets/hetta_brand_tile.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_wordmark.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The first onboarding page: the brand tile, the wordmark and the tagline.
class OnboardingBrandPage extends StatelessWidget {
  const OnboardingBrandPage({
    super.key,
    required this.wordmark,
    required this.tagline,
  });

  final String wordmark;
  final String tagline;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HettaBrandTile(size: 120),
          const SizedBox(height: 28),
          OnboardingWordmark(wordmark),
          const SizedBox(height: 16),
          Text(
            tagline,
            textAlign: TextAlign.center,
            style: AppTextStyles.display.copyWith(color: AppColors.ink700),
          ),
        ],
      ),
    ),
  );
}
