import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_discount_badge.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// A product's price; on sale, the old price struck through next to it and
/// the discount, so an offer reads at a glance.
class ProductPriceLine extends StatelessWidget {
  const ProductPriceLine({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final int? percent = product.discountPercent;
    final int? original = product.originalPriceInPiasters;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          Formatters.formatPiasters(product.priceInPiasters, lang),
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: percent == null ? AppColors.onSurface : AppColors.offerRed,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (percent != null && original != null) ...[
          Text(
            Formatters.formatPiasters(original, lang),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.ink500,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          AppDiscountBadge(percent: percent, compact: true),
        ],
      ],
    );
  }
}
