import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_discount_badge.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/widgets/nearby_place_card.dart';
import 'package:hetta/features/places/presentation/widgets/place_rating_tag.dart';
import 'package:material_ui/material_ui.dart';

/// The place's name and description, then rating, the bill for two and how
/// far it is, its discount, and whether it is open with its hours.
class StoreSummary extends StatelessWidget {
  const StoreSummary({super.key, required this.store, this.distanceKm});

  final PartnerPlace store;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String description = store.description(lang);
    final TextStyle meta = AppTextStyles.body.copyWith(
      color: AppColors.ink700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final double? rating = store.rating;
    final int? forTwo = store.priceForTwoPiasters;
    final double? km = distanceKm;
    final bool hasHours = store.opensAt.isNotEmpty && store.closesAt.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          store.name(lang),
          style: AppTextStyles.headline.copyWith(color: AppColors.onSurface),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(description, style: meta),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (rating != null) PlaceRatingTag(rating: rating, large: true),
            if (forTwo != null)
              Text(
                l10n.placePriceForTwo(Formatters.formatPiasters(forTwo, lang)),
                style: meta,
              ),
            if (km != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppIcons.location, size: 16, color: AppColors.ink500),
                  const SizedBox(width: 2),
                  Text(
                    l10n.placeDistanceKm(NearbyPlaceCard.km(km)),
                    style: meta,
                  ),
                ],
              ),
            if (store.discountPercent case final int percent)
              AppDiscountBadge(percent: percent),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              AppIcons.timer,
              size: 18,
              color: AppColors.readableOn(
                AppColors.page,
                store.acceptsOrders ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                [
                  store.acceptsOrders ? l10n.storeOpen : l10n.storeClosed,
                  if (hasHours) l10n.storeHours(store.opensAt, store.closesAt),
                ].join(' · '),
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
        if (store.address.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            store.address,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ],
      ],
    );
  }
}
