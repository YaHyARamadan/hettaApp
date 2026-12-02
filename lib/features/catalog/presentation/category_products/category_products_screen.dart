import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/widgets/view_cart_bar.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/presentation/category_products/cubit/category_products_cubit.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_header.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_products_skeleton.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/product_list.dart';
import 'package:material_ui/material_ui.dart';

/// A category's products, with the "View cart" bar while the cart has items.
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    this.title,
  });

  final String categoryId;

  /// The category name, passed by the caller; deep links fall back to a
  /// generic title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoryProductsCubit>(
      create: (_) =>
          getIt<CategoryProductsCubit>(param1: categoryId, param2: lang)
            ..load(),
      child: _CategoryProductsView(title: title),
    );
  }
}

class _CategoryProductsView extends StatelessWidget {
  const _CategoryProductsView({required this.title});

  final String? title;

  void _addToCart(BuildContext context, Product product) {
    context.read<CartCubit>().add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).productAdded)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CategoryProductsCubit cubit = context.read<CategoryProductsCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: const ViewCartBar(),
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              CategoryHeader(title: title ?? l10n.categoriesTitle),
              const SizedBox(height: 16),
              BlocBuilder<CategoryProductsCubit, LoadState<List<Product>>>(
                builder: (context, state) => AppLoadStateView<List<Product>>(
                  state: state,
                  loading: const CategoryProductsSkeleton(),
                  onRetry: cubit.load,
                  isEmpty: (products) => products.isEmpty,
                  empty: AppEmptyView(
                    icon: AppIcons.storefront,
                    message: l10n.productsEmpty,
                  ),
                  builder: (products) => ProductList(
                    products: products,
                    onOpen: (product) => context.pushNamed(
                      RouteNames.product,
                      pathParameters: {'productId': product.id},
                    ),
                    onAdd: (product) => _addToCart(context, product),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
