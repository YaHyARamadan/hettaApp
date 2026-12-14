import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_offer_cta.dart';
import 'package:material_ui/material_ui.dart';

/// An offer in the home carousel: a deep ink card with the brand light in
/// the corner, the title and a "Shop now" chip, and the food picture.
class HomeOfferCard extends StatelessWidget {
  const HomeOfferCard({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppPressable(
      child: Material(
        color: AppColors.inkSolid,
        borderRadius: AppRadii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.pushNamed(RouteNames.offers),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: AlignmentDirectional(0.9, -0.6),
                radius: 1.1,
                colors: [Color(0x66FFC107), Color(0x00FFC107)],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      18,
                      16,
                      4,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headline.copyWith(
                            fontSize: 19,
                            color: AppColors.onSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          offer.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.ink300,
                          ),
                        ),
                        const SizedBox(height: 12),
                        HomeOfferCta(label: l10n.homeShopNow),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 132,
                  child: AppNetworkImage(
                    source: offer.imageUrl,
                    fit: AppNetworkImage.pictureFit(offer.imageUrl),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
