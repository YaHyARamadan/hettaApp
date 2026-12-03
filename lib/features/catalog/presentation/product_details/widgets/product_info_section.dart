import 'package:hetta/features/catalog/presentation/product_details/widgets/discount_badge.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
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
          style: AppTextStyles.headline.copyWith(color: AppColors.onSurface),
        ),
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            product.description,
            style: AppTextStyles.body.copyWith(
              color: AppColors.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              Formatters.formatPiasters(product.priceInPiasters, lang),
              style: AppTextStyles.headline.copyWith(
                color: AppColors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (original != null && discount != null) ...[
              const SizedBox(width: 8),
              Text(
                Formatters.formatPiasters(original, lang),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.6),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const Spacer(),
              DiscountBadge(percent: discount),
            ],
          ],
        ),
      ],
    );
  }
}
