import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/cart_content.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/proceed_to_checkout_bar.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/widgets/pricing_refresher.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:material_ui/material_ui.dart';

/// The cart. Its state lives in the app-wide CartCubit.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PricingRefresher(
      child: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState state) => Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: state.isEmpty
              ? null
              : ProceedToCheckoutBar(
                  onPressed: () => context.pushNamed(RouteNames.checkout),
                ),
          body: AppGradientBackground(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppBackHeader(
                    title: l10n.cartTitle,
                    trailing: state.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.cartClear,
                            onPressed: context.read<CartCubit>().clear,
                            icon: const Icon(AppIcons.delete),
                          ),
                  ),
                ),
                Expanded(
                  child: state.isEmpty
                      ? AppEmptyView(
                          icon: AppIcons.cart,
                          message: l10n.cartEmpty,
                          actionLabel: l10n.cartBrowse,
                          onAction: () => context.goNamed(RouteNames.home),
                        )
                      : CartContent(state: state),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
