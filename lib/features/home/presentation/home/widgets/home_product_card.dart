import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_product_card.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:material_ui/material_ui.dart';

class HomeProductCard extends StatelessWidget {
  const HomeProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => AppProductCard(
    name: product.name,
    priceInPiasters: product.priceInPiasters,
    imageUrl: product.imageUrl,
    addLabel: AppLocalizations.of(context).homeAddToCartLabel,
    onTap: () => context.pushNamed(
      RouteNames.product,
      pathParameters: {'productId': product.id},
    ),
    onAdd: () {
      context.read<CartCubit>().add(product);
      AppSnackBar.success(context, AppLocalizations.of(context).productAdded);
    },
  );
}
