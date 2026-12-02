import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// An offer: its image (or a tag icon), title, subtitle and "Order now".
class OfferTile extends StatelessWidget {
  const OfferTile({super.key, required this.offer, required this.onOrder});

  final Offer offer;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    onTap: onOrder,
    padding: const EdgeInsets.all(12),
    child: Column(
      children: [
        Expanded(
          child: offer.imageUrl.isEmpty
              ? const Center(
                  child: AppIconCircle(
                    icon: AppIcons.offer,
                    size: 72,
                    backgroundColor: AppColors.error,
                    iconColor: AppColors.onError,
                  ),
                )
              : AppNetworkImage(
                  source: offer.imageUrl,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(16),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          offer.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        Text(
          offer.subtitle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurface.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: onOrder,
          iconAlignment: IconAlignment.end,
          icon: const Icon(AppIcons.arrowForward, size: 16),
          label: Text(AppLocalizations.of(context).offersOrderNow),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.onSurface,
            foregroundColor: AppColors.onSecondary,
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
        ),
      ],
    ),
  );
}
