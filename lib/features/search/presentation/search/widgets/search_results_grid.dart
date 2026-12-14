import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_product_card.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// Search results in a two-column grid of product cards.
class SearchResultsGrid extends StatelessWidget {
  const SearchResultsGrid({
    super.key,
    required this.products,
    required this.onAddToCart,
  });

  final List<Product> products;
  final ValueChanged<Product> onAddToCart;

  @override
  Widget build(BuildContext context) {
    final String addLabel = AppLocalizations.of(context).homeAddToCartLabel;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: products.length,
        itemBuilder: (BuildContext context, int index) {
          final Product product = products[index];
          return AppProductCard(
            name: product.name,
            priceInPiasters: product.priceInPiasters,
            imageUrl: product.imageUrl,
            originalPriceInPiasters: product.originalPriceInPiasters,
            addLabel: addLabel,
            onAdd: () => onAddToCart(product),
          );
        },
      ),
    );
  }
}
