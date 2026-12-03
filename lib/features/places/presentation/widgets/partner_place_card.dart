import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:material_ui/material_ui.dart';

class PartnerPlaceCard extends StatelessWidget {
  const PartnerPlaceCard({super.key, required this.place, required this.onTap});

  final PartnerPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return SizedBox(
      width: 200,
      child: AppSurfaceCard(
        onTap: onTap,
        borderRadius: 18,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(AppIcons.storefront, color: AppColors.accent),
            const SizedBox(height: 6),
            Text(
              place.name(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              place.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
