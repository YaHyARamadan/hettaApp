import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_product_card.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:material_ui/material_ui.dart';

/// The favorites as two columns of product cards. A card opens the product;
/// its plus adds one to the cart.
class FavoritesGrid extends StatelessWidget {
  const FavoritesGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return AppStaggerIn(
          index: index,
          child: AppProductCard(
            name: product.name,
            priceInPiasters: product.priceInPiasters,
            imageUrl: product.imageUrl,
            originalPriceInPiasters: product.originalPriceInPiasters,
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
    );
  }
}
