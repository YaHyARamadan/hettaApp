import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_art.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// An offer in the grid on a plain white card: its picture, title, one
/// line under it and "Order now". The whole card opens it.
class OfferTile extends StatelessWidget {
  const OfferTile({super.key, required this.offer, required this.onOrder});

  final Offer offer;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    onTap: onOrder,
    padding: const EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceCream,
              borderRadius: AppRadii.cardAll,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Center(
                child: OfferArt(
                  offer: offer,
                  size: constraints.biggest.shortestSide - 8,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offer.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  height: 1.3,
                ),
              ),
              if (offer.subtitle.isNotEmpty)
                Text(
                  offer.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context).offersOrderNow,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    AppIcons.arrowForward,
                    size: 16,
                    color: AppColors.onSurface,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
