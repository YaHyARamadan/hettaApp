import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:material_ui/material_ui.dart';

/// The courier: photo, name, rating and a call action.
class RiderCard extends StatelessWidget {
  const RiderCard({super.key, required this.rider, required this.onCall});

  final Rider rider;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipOval(
            child: ColoredBox(
              color: AppColors.primary,
              child: AppNetworkImage(
                source: rider.imageUrl,
                width: 56,
                height: 56,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.trackingYourRider,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(
                  rider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      AppIcons.star,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rider.rating.toStringAsFixed(1),
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onCall,
            tooltip: l10n.trackingCallRider,
            icon: const AppIconCircle(icon: AppIcons.call, size: 48),
          ),
        ],
      ),
    );
  }
}
