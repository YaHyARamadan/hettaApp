import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_discount_badge.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/widgets/place_rating_tag.dart';
import 'package:material_ui/material_ui.dart';

/// A restaurant or shop near the customer: its picture, name, rating, the
/// usual bill for two and how far it is.
class NearbyPlaceCard extends StatelessWidget {
  const NearbyPlaceCard({super.key, required this.nearby, required this.onTap});

  final NearbyPlace nearby;
  final VoidCallback onTap;

  static const double width = 196;
  static const double imageHeight = 92;

  /// "0.4", "2.5", "12": one decimal under 10 km.
  static String km(double distance) =>
      distance < 10 ? distance.toStringAsFixed(1) : distance.round().toString();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final PartnerPlace place = nearby.place;
    final double? rating = place.rating;
    final int? priceForTwo = place.priceForTwoPiasters;
    final double? distance = nearby.distanceKm;
    final TextStyle meta = AppTextStyles.caption.copyWith(
      color: AppColors.ink700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return SizedBox(
      width: width,
      child: AppPressable(
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.cardAll,
            side: BorderSide(color: AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppNetworkImage(source: place.cardImage),
                      if (place.discountPercent case final int percent)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          child: AppDiscountBadge(
                            percent: percent,
                            compact: true,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (rating != null) ...[
                            PlaceRatingTag(rating: rating),
                            const SizedBox(width: 8),
                          ],
                          if (priceForTwo != null)
                            Expanded(
                              child: Text(
                                l10n.placePriceForTwo(
                                  Formatters.formatPiasters(priceForTwo, lang),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: meta,
                              ),
                            )
                          else
                            const Spacer(),
                          if (distance != null) ...[
                            const SizedBox(width: 8),
                            Icon(
                              AppIcons.location,
                              size: 14,
                              color: AppColors.ink500,
                            ),
                            Text(
                              l10n.placeDistanceKm(km(distance)),
                              style: meta,
                            ),
                          ],
                        ],
                      ),
                    ],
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
