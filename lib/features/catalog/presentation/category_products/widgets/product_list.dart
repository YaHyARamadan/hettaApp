import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/product_list_tile.dart';
import 'package:material_ui/material_ui.dart';

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.onOpen,
    required this.onAdd,
  });

  final List<Product> products;
  final ValueChanged<Product> onOpen;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final Product product in products)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ProductListTile(
            product: product,
            onTap: () => onOpen(product),
            onAdd: () => onAdd(product),
          ),
        ),
    ],
  );
}
