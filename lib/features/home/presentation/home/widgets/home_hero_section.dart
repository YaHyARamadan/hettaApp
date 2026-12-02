import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

const String _heroRiderAsset =
    'assets/images/onboarding/onboarding_delivery.png';
const String _alexandriaPatternAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';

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
            PositionedDirectional(
              start: -18,
              end: -18,
              bottom: 0,
              height: 64,
              child: Image.asset(
                _alexandriaPatternAsset,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.high,
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 24,
              width: 172,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeHeroLine1,
                    style: AppTextStyles.display.copyWith(fontSize: 26),
                  ),
                  Text(
                    l10n.homeHeroLine2,
                    style: AppTextStyles.display.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: 4,
                    width: 108,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              end: -10,
              bottom: 70,
              width: 216,
              height: 184,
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
