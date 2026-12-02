import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/checkout_form.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/checkout_skeleton.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/place_order_bar.dart';
import 'package:material_ui/material_ui.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CheckoutCubit>(
      create: (_) => getIt<CheckoutCubit>()..load(lang),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView();

  void _placeOrder(BuildContext context) {
    final cart = context.read<CartCubit>().state;
    context.read<CheckoutCubit>().placeOrder(
      cart.items,
      promoCode: cart.promoCode,
    );
  }

  /// The order went through: empty the cart and show the confirmation in
  /// place of the checkout flow, so back doesn't return to it.
  void _onStateChanged(BuildContext context, CheckoutState state) {
    if (state is! CheckoutReady) return;
    if (state.placedOrderId case final String orderId) {
      HapticFeedback.heavyImpact();
      context.read<CartCubit>().clear();
      context.goNamed(
        RouteNames.orderPlaced,
        pathParameters: {'orderId': orderId},
      );
    } else if (state.placeFailure case final failure?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              failureMessage(AppLocalizations.of(context), failure),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (previous, current) =>
          current is CheckoutReady &&
          (current.placedOrderId != null || current.placeFailure != null),
      listener: _onStateChanged,
      builder: (BuildContext context, CheckoutState state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: state is CheckoutReady
            ? PlaceOrderBar(
                isLoading: state.isPlacing,
                onPressed: state.canPlace ? () => _placeOrder(context) : null,
              )
            : null,
        body: AppGradientBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppBackHeader(title: l10n.checkoutTitle),
              ),
              Expanded(
                child: switch (state) {
                  CheckoutLoading() => const CheckoutSkeleton(),
                  CheckoutLoadError(:final failure) => AppErrorView(
                    message: failureMessage(l10n, failure),
                    retryLabel: l10n.homeRetry,
                    onRetry: () => context.read<CheckoutCubit>().load(
                      Localizations.localeOf(context).languageCode,
                    ),
                  ),
                  CheckoutReady() => CheckoutForm(state: state),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
