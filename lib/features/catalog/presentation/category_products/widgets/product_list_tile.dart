import 'package:flutter/services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/presentation/widgets/product_price_line.dart';
import 'package:material_ui/material_ui.dart';

/// A product row: image, name, short description, price (with the old
/// price and discount when on sale) and quick add.
class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Hero(
            tag: 'product-${product.id}',
            child: AppNetworkImage(
              source: product.imageUrl,
              width: 72,
              height: 72,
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
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
                const SizedBox(height: 6),
                ProductPriceLine(product: product),
              ],
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).homeAddToCartLabel,
            onPressed: () {
              HapticFeedback.lightImpact();
              onAdd();
            },
            icon: const AppIconCircle(icon: AppIcons.add, size: 30),
          ),
        ],
      ),
    );
  }
}
