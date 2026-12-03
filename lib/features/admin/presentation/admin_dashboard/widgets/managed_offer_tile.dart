import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:material_ui/material_ui.dart';

/// An offer row; hidden offers are dimmed with an eye-off icon.
class ManagedOfferTile extends StatelessWidget {
  const ManagedOfferTile({super.key, required this.offer, required this.onTap});

  final ManagedOffer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    return Opacity(
      opacity: offer.active ? 1 : 0.55,
      child: AppSurfaceCard(
        onTap: onTap,
        borderRadius: 16,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 56,
              child: AppNetworkImage(
                source: offer.imageUrl,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? offer.titleAr : offer.titleEn,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    ar ? offer.subtitleAr : offer.subtitleEn,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (!offer.active)
              const Icon(Icons.visibility_off_outlined, size: 20),
            const Icon(AppIcons.chevronForward),
          ],
        ),
      ),
    );
  }
}
