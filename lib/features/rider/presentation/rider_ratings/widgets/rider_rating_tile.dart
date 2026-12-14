import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/time_ago.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:material_ui/material_ui.dart';

/// One rating: the stars, who gave or got it, the order and when.
class RiderRatingTile extends StatelessWidget {
  const RiderRatingTile({super.key, required this.rating});

  final RiderRating rating;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String who = rating.otherName.isEmpty
        ? l10n.riderRatingsCustomer
        : rating.otherName;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Semantics(
            label: l10n.riderRateStars(rating.stars),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int star = 1; star <= 5; star++)
                    Icon(
                      star <= rating.stars
                          ? AppIcons.star
                          : AppIcons.starOutline,
                      size: 18,
                      color: star <= rating.stars
                          ? AppColors.star
                          : AppColors.ink300,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  who,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '#${rating.orderId} · ${timeAgo(l10n, rating.ratedAt)}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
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
