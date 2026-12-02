import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/add_to_cart_bar.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_details_body.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_details_skeleton.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_top_bar.dart';
import 'package:material_ui/material_ui.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<ProductDetailsCubit>(
      create: (BuildContext context) {
        // The heart needs to know which products are already favorites.
        context.read<FavoritesCubit>().ensureLoaded(lang);
        return getIt<ProductDetailsCubit>()
          ..load(productId: productId, languageCode: lang);
      },
      child: _ProductDetailsView(productId: productId),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  const _ProductDetailsView({required this.productId});

  final String productId;

  /// Adds the configured product to the cart and returns to the list.
  void _addToCart(BuildContext context, ProductDetailsLoaded state) {
    context.read<CartCubit>().add(
      state.details.product,
      size: state.selectedSize,
      addOns: state.selectedAddOns,
      quantity: state.quantity,
    );
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).productAdded)),
      );
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (BuildContext context, ProductDetailsState state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: state is ProductDetailsLoaded
            ? AddToCartBar(
                totalInPiasters: state.totalInPiasters,
                onPressed: () => _addToCart(context, state),
              )
            : null,
        body: AppGradientBackground(
          child: Column(
            children: [
              ProductTopBar(
                productId: productId,
                trailing: state is ProductDetailsLoaded
                    ? FavoriteButton(product: state.details.product)
                    : null,
              ),
              Expanded(
                child: switch (state) {
                  ProductDetailsLoading() => const ProductDetailsSkeleton(),
                  ProductDetailsError(:final failure) => AppErrorView(
                    message: failureMessage(l10n, failure),
                    retryLabel: l10n.homeRetry,
                    onRetry: () => context.read<ProductDetailsCubit>().load(
                      productId: productId,
                      languageCode: Localizations.localeOf(context)
                          .languageCode,
                    ),
                  ),
                  ProductDetailsLoaded() => ProductDetailsBody(state: state),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
