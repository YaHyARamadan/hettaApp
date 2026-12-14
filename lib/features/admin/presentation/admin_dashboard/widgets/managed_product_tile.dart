import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:material_ui/material_ui.dart';

/// A catalog row: picture, name in the app's language, category and price.
class ManagedProductTile extends StatelessWidget {
  const ManagedProductTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  final ManagedProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return AppSurfaceCard(
      onTap: onTap,
      borderRadius: 16,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: AppNetworkImage(
              source: product.imageUrl,
              fit: AppNetworkImage.pictureFit(product.imageUrl),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang == 'ar' ? product.nameAr : product.nameEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  product.categoryId,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
            ),
          ),
          if (product.isPopular)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Icon(AppIcons.star, color: AppColors.star, size: 18),
            ),
          Text(
            Formatters.formatPiasters(product.priceInPiasters, lang),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
