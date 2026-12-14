import 'package:hetta/core/widgets/app_discount_badge.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// Name, description, and the price with the old price and discount when on
/// sale.
class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final int? original = product.originalPriceInPiasters;
    final int? discount = product.discountPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: AppTextStyles.title.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            product.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(color: AppColors.ink500),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              Formatters.formatPiasters(product.priceInPiasters, lang),
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (original != null && discount != null) ...[
              const SizedBox(width: 8),
              Text(
                Formatters.formatPiasters(original, lang),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.ink500,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const Spacer(),
              AppDiscountBadge(percent: discount),
            ],
          ],
        ),
      ],
    );
  }
}
