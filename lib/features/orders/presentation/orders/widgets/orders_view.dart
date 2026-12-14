import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_cubit.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_state.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/order_filter_bar.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/orders_header.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/orders_list.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/orders_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrdersCubit cubit = context.read<OrdersCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (BuildContext context, OrdersState state) => Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 4, 0),
                  child: OrdersHeader(
                    onClear: state.orders.any((o) => !o.status.isActive)
                        ? cubit.clearHistory
                        : null,
                  ),
                ),
                OrderFilterBar(
                  selected: state.filter,
                  onSelected: cubit.selectFilter,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      switch (state.status) {
                        OrdersLoadStatus.loading => const OrdersSkeleton(),
                        OrdersLoadStatus.error => AppErrorView(
                          failure: state.failure!,
                          onRetry: cubit.load,
                        ),
                        OrdersLoadStatus.loaded when state.filtered.isEmpty =>
                          AppEmptyView(
                            icon: AppIcons.receipt,
                            title: state.orders.isEmpty
                                ? l10n.ordersEmptyTitle
                                : null,
                            message: state.orders.isEmpty
                                ? l10n.ordersEmpty
                                : l10n.ordersEmptyFilter,
                            actionLabel: state.orders.isEmpty
                                ? l10n.ordersStartOrdering
                                : null,
                            onAction: () => context.goNamed(RouteNames.home),
                          ),
                        OrdersLoadStatus.loaded => OrdersList(
                          orders: state.filtered,
                          onOpen: (order) => context.pushNamed(
                            RouteNames.orderDetails,
                            pathParameters: {'orderId': order.id},
                          ),
                        ),
                      },
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
