import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/widgets/rider_ratings_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// On the rider's account page: the way to every rating, the ones
/// customers gave them and the ones they gave customers.
class RiderRatingsCard extends StatelessWidget {
  const RiderRatingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      onTap: () => RiderRatingsSheet.show(context),
      child: Row(
        children: [
          Icon(AppIcons.star, color: AppColors.star, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.riderRatingsTitle,
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.riderRatingsHint,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink700,
                  ),
                ),
              ],
            ),
          ),
          Icon(AppIcons.chevronForward, color: AppColors.ink500),
        ],
      ),
    );
  }
}
