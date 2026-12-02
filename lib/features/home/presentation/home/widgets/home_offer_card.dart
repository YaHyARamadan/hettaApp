import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

class HomeOfferCard extends StatelessWidget {
  const HomeOfferCard({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(20),
      ),
      // Let the pizza break out of the card for the requested half-overflow
      // treatment while keeping the card background rounded.
      clipBehavior: Clip.none,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -48,
            top: -24,
            bottom: -24,
            child: AppNetworkImage(
              source: offer.imageUrl,
              width: 232,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 154, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline.copyWith(fontSize: 20),
                ),
                Text(
                  offer.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => context.pushNamed(RouteNames.offers),
                  icon: const Icon(AppIcons.arrowForward, size: 16),
                  label: Text(l10n.homeShopNow),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onPrimary,
                    foregroundColor: AppColors.onSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.onSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: const StadiumBorder(),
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
