import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/cart/cart.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_products_skeleton.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/product_list.dart';
import 'package:hetta/features/catalog/presentation/store/cubit/store_cubit.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_info_card.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// A partner store: its info and hours, its products, and "order anything
/// from here" for what isn't listed.
class StoreView extends StatelessWidget {
  const StoreView({super.key});

  void _add(BuildContext context, Product product) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CartCubit cart = context.read<CartCubit>();
    if (cart.isFromAnotherStore(product)) {
      AppSnackBar.error(context, l10n.cartOtherStore);
      return;
    }
    cart.add(product);
    AppSnackBar.success(context, l10n.productAdded);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final StoreCubit cubit = context.read<StoreCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: const ViewCartBar(),
      body: AppGradientBackground(
        child: BlocBuilder<StoreCubit, LoadState<StorePage>>(
          builder: (context, state) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              AppBackHeader(
                title: state is Loaded<StorePage>
                    ? state.data.store.name(
                        Localizations.localeOf(context).languageCode,
                      )
                    : '',
              ),
              AppLoadStateView<StorePage>(
                state: state,
                loading: const CategoryProductsSkeleton(),
                onRetry: cubit.load,
                builder: (page) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StoreInfoCard(store: page.store),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.pushNamed(
                        RouteNames.newRequest,
                        extra: page.store,
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: Text(l10n.storeOrderAnything),
                    ),
                    const SizedBox(height: 16),
                    if (page.products.isEmpty)
                      AppEmptyView(
                        icon: AppIcons.storefront,
                        message: l10n.productsEmpty,
                      )
                    else
                      ProductList(
                        products: page.products,
                        onOpen: (product) => context.pushNamed(
                          RouteNames.product,
                          pathParameters: {'productId': product.id},
                        ),
                        onAdd: (product) => _add(context, product),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
