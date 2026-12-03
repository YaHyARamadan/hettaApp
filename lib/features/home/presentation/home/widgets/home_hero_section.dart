import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

const String _skylineAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';
const String _heroRiderAsset =
    'assets/images/onboarding/onboarding_delivery.png';

class HomeHeroSection extends StatelessWidget {
  const HomeHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: SizedBox(
        height: 258,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The skyline sits behind the rider, faint, as in the design.
            const PositionedDirectional(
              start: -18,
              end: -18,
              bottom: 0,
              height: 150,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.3,
                  child: Image(
                    image: AssetImage(_skylineAsset),
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 20,
              width: 180,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeHeroLine1,
                    style: AppTextStyles.headline,
                  ),
                  Text(
                    l10n.homeHeroLine2,
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 64,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              end: -4,
              bottom: 24,
              width: 236,
              height: 214,
              child: AppNetworkImage(
                source: _heroRiderAsset,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
