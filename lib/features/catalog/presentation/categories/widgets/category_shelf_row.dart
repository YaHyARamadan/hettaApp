import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_product_card.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// One category's products side by side, under the shelf tabs.
class CategoryShelfRow extends StatelessWidget {
  const CategoryShelfRow({super.key, required this.shelf});

  final CategoryShelf shelf;

  static const double _cardWidth = 128;
  static const double height = 196;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: shelf.products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final Product product = shelf.products[index];
          return SizedBox(
            width: _cardWidth,
            child: AppProductCard(
              name: product.name,
              priceInPiasters: product.priceInPiasters,
              originalPriceInPiasters: product.originalPriceInPiasters,
              imageUrl: product.imageUrl,
              addLabel: l10n.homeAddToCartLabel,
              onTap: () => context.pushNamed(
                RouteNames.product,
                pathParameters: {'productId': product.id},
              ),
              onAdd: () {
                context.read<CartCubit>().add(product);
                AppSnackBar.success(context, l10n.productAdded);
              },
            ),
          );
        },
      ),
    );
  }
}
