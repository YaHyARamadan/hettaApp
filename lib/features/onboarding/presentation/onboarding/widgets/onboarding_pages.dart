import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_brand_page.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_info_page.dart';
import 'package:material_ui/material_ui.dart';

const String _deliveryIllustration =
    'assets/images/onboarding/onboarding_delivery.png';
const String _shoppingIllustration =
    'assets/images/onboarding/onboarding_shopping.webp';

/// The three onboarding pages: the brand, delivery and shopping.
class OnboardingPages extends StatelessWidget {
  const OnboardingPages({
    super.key,
    required this.controller,
    required this.onPageChanged,
  });

  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PageView(
      controller: controller,
      onPageChanged: onPageChanged,
      children: [
        OnboardingBrandPage(
          wordmark: l10n.appName,
          tagline: l10n.onboardingTagline,
        ),
        OnboardingInfoPage(
          illustration: _deliveryIllustration,
          title: l10n.onboardingPage2Title,
          subtitle: l10n.onboardingPage2Subtitle,
          illustrationScale: 1.0,
        ),
        OnboardingInfoPage(
          illustration: _shoppingIllustration,
          title: l10n.onboardingPage3Title,
          subtitle: l10n.onboardingPage3Subtitle,
        ),
      ],
    );
  }
}
