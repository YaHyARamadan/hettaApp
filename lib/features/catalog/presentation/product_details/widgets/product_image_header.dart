import 'package:hetta/features/catalog/presentation/product_details/widgets/rating_tag.dart';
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
              child: RatingTag(rating: rating),
            ),
        ],
      ),
    );
  }
}
