import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Delivery is as soon as possible; scheduled delivery isn't offered yet.
class DeliveryTimeCard extends StatelessWidget {
  const DeliveryTimeCard({super.key});

  /// The usual estimate, matching the server's default ETA.
  static const int estimatedMinutes = 25;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      child: Row(
        children: [
          const Icon(AppIcons.timer, color: AppColors.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.checkoutDeliveryTime,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Text(
            l10n.checkoutAsap(estimatedMinutes),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
