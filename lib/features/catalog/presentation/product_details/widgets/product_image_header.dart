import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// The large product image, with a "Top rated ★ 4.8" tag when rated.
class ProductImageHeader extends StatelessWidget {
  const ProductImageHeader({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final double? rating = product.rating;
    return SizedBox(
      height: 240,
      child: Stack(
        children: [
          Positioned.fill(
            child: Hero(
              tag: 'product-${product.id}',
              child: AppNetworkImage(
                source: product.imageUrl,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          if (rating != null)
            PositionedDirectional(
              top: 8,
              start: 0,
              child: _RatingTag(rating: rating),
            ),
        ],
      ),
    );
  }
}

class _RatingTag extends StatelessWidget {
  const _RatingTag({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: ShapeDecoration(
      color: AppColors.surfaceCream,
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context).productTopRated,
          style: AppTextStyles.caption.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(width: 4),
        const Icon(AppIcons.star, size: 16, color: AppColors.primary),
        Text(
          rating.toStringAsFixed(1),
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
      ],
    ),
  );
}
