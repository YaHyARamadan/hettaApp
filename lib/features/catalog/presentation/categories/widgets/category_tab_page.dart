import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/catalog/presentation/category_products/cubit/category_products_cubit.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_products_skeleton.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/product_list.dart';
import 'package:hetta/features/places/presentation/widgets/partner_places_strip.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// One category's page under the tab strip: its places, then its products.
/// It keeps its products while another tab is shown, so going back
/// shows them at once.
class CategoryTabPage extends StatefulWidget {
  const CategoryTabPage({super.key, required this.category});

  final Category category;

  @override
  State<CategoryTabPage> createState() => _CategoryTabPageState();
}

class _CategoryTabPageState extends State<CategoryTabPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _add(BuildContext context, Product product) {
    context.read<CartCubit>().add(product);
    AppSnackBar.success(context, AppLocalizations.of(context).productAdded);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoryProductsCubit>(
      create: (_) => CategoryProductsCubit(
        categoryId: widget.category.id,
        languageCode: lang,
      )..load(),
      child: Builder(
        builder: (context) {
          final CategoryProductsCubit cubit = context
              .read<CategoryProductsCubit>();
          return RefreshIndicator(
            onRefresh: () => cubit.load(silent: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                PartnerPlacesStrip(categoryId: widget.category.id),
                BlocBuilder<CategoryProductsCubit, LoadState<List<Product>>>(
                  builder: (context, state) => AppLoadStateView<List<Product>>(
                    state: state,
                    loading: const CategoryProductsSkeleton(),
                    onRetry: cubit.load,
                    isEmpty: (products) => products.isEmpty,
                    empty: AppEmptyView(
                      icon: AppIcons.storefront,
                      message: AppLocalizations.of(context).productsEmpty,
                    ),
                    builder: (products) => ProductList(
                      products: products,
                      onOpen: (product) => context.pushNamed(
                        RouteNames.product,
                        pathParameters: {'productId': product.id},
                      ),
                      onAdd: (product) => _add(context, product),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
