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
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_actions_bar.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_details_content.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_details_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<OrderDetailsCubit>(
    create: (_) => getIt<OrderDetailsCubit>()..load(orderId),
    child: _OrderDetailsView(orderId: orderId),
  );
}

class _OrderDetailsView extends StatelessWidget {
  const _OrderDetailsView({required this.orderId});

  final String orderId;

  /// A reorder is ready: put the products in the cart and open it. A failed
  /// action shows its message.
  void _onChanged(BuildContext context, OrderDetailsState state) {
    if (state is! OrderDetailsLoaded) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<ReorderLine>? lines = state.reorderLines;
    if (lines != null) {
      final CartCubit cart = context.read<CartCubit>();
      for (final ReorderLine line in lines) {
        cart.add(line.product, quantity: line.quantity);
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderReorderAdded)));
      context.pushNamed(RouteNames.cart);
    } else if (state.actionFailure case final failure?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<OrderDetailsCubit, OrderDetailsState>(
      listenWhen: (previous, current) =>
          current is OrderDetailsLoaded &&
          (current.reorderLines != null || current.actionFailure != null),
      listener: _onChanged,
      builder: (BuildContext context, OrderDetailsState state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: state is OrderDetailsLoaded
            ? OrderActionsBar(state: state)
            : null,
        body: AppGradientBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppBackHeader(title: l10n.trackingOrderDetails),
              ),
              Expanded(
                child: switch (state) {
                  OrderDetailsLoading() => const OrderDetailsSkeleton(),
                  OrderDetailsError(:final failure) => AppErrorView(
                    message: failureMessage(l10n, failure),
                    retryLabel: l10n.homeRetry,
                    onRetry: () =>
                        context.read<OrderDetailsCubit>().load(orderId),
                  ),
                  OrderDetailsLoaded() => OrderDetailsContent(
                    details: state.details,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
