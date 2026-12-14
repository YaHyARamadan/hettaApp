import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/presentation/rider_stats/widgets/rider_stat_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's rating in stars, how many rated them, and their deliveries.
class RiderStatsView extends StatelessWidget {
  const RiderStatsView({super.key, required this.stats});

  final RiderStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool rated = stats.ratings > 0;
    // A white card like the rest of the rider's pages: dark text, yellow
    // stars, and the two counts on a soft tile so they read at a glance.
    return AppSurfaceCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            l10n.riderRating,
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: rated
                ? '${stats.averageRating.toStringAsFixed(1)} / 5'
                : l10n.riderNoRatingsYet,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 1; i <= 5; i++)
                    Icon(
                      i <= stats.averageRating.round()
                          ? AppIcons.star
                          : AppIcons.rate,
                      color: AppColors.star,
                      size: 32,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            rated
                ? '${stats.averageRating.toStringAsFixed(1)} · '
                      '${l10n.riderRatingsCount(stats.ratings)}'
                : l10n.riderNoRatingsYet,
            style: AppTextStyles.title.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              RiderStatTile(
                value: '${stats.delivered}',
                label: l10n.riderDeliveredTotal,
              ),
              const SizedBox(width: 12),
              RiderStatTile(
                value: '${stats.deliveredToday}',
                label: l10n.riderDeliveredToday,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
