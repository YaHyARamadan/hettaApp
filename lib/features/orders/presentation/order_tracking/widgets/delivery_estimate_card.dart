import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// The confident status headline: the estimated delivery time, or a
/// "delivered" message once the order arrived.
class DeliveryEstimateCard extends StatelessWidget {
  const DeliveryEstimateCard({
    super.key,
    required this.etaMinutes,
    required this.delivered,
  });

  final int etaMinutes;
  final bool delivered;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            delivered ? AppIcons.check : AppIcons.timer,
            size: 32,
            color: AppColors.onSurface,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              children: [
                Text(
                  delivered ? l10n.trackingDelivered : l10n.trackingEtaLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                if (!delivered)
                  Text(
                    l10n.trackingEtaMinutes(etaMinutes),
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
