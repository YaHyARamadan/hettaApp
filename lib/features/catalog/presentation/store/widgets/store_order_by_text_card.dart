import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// "Write your order": anything from this place, in the customer's words.
/// Riders see it as an order from here and send prices.
class StoreOrderByTextCard extends StatelessWidget {
  const StoreOrderByTextCard({
    super.key,
    required this.placeName,
    required this.onTap,
  });

  final String placeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      color: AppColors.primary,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.inkSolid,
              borderRadius: AppRadii.cardAll,
            ),
            child: const Icon(
              AppIcons.edit,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.storeOrderByTextTitle,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  l10n.storeOrderByTextBody(placeName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            AppIcons.arrowForward,
            size: 20,
            color: AppColors.onPrimary,
          ),
        ],
      ),
    );
  }
}
