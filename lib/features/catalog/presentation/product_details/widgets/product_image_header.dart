import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/rating_tag.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// The product picture on a white card, with a "Top rated ★ 4.8" tag when rated.
class ProductImageHeader extends StatelessWidget {
  const ProductImageHeader({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final double? rating = product.rating;
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardAll,
        border: Border.all(color: AppColors.line),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Hero(
                tag: 'product-${product.id}',
                child: AppNetworkImage(
                  source: product.imageUrl,
                  fit: AppNetworkImage.pictureFit(product.imageUrl),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          if (rating != null)
            PositionedDirectional(
              top: 8,
              start: 8,
              child: RatingTag(rating: rating),
            ),
        ],
      ),
    );
  }
}
