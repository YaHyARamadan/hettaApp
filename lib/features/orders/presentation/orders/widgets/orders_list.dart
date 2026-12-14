import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/order_card.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/orders_group_title.dart';
import 'package:material_ui/material_ui.dart';

/// The orders, those still on their way first under their own title, then
/// the earlier ones.
class OrdersList extends StatelessWidget {
  const OrdersList({super.key, required this.orders, required this.onOpen});

  final List<OrderSummary> orders;
  final ValueChanged<OrderSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<OrderSummary> now = [
      for (final OrderSummary order in orders)
        if (order.status.isActive) order,
    ];
    final List<OrderSummary> earlier = [
      for (final OrderSummary order in orders)
        if (!order.status.isActive) order,
    ];
    // One title alone says nothing: only both groups get theirs.
    final bool titled = now.isNotEmpty && earlier.isNotEmpty;
    int index = 0;
    Widget card(OrderSummary order) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppStaggerIn(
        index: index++,
        child: OrderCard(order: order, onTap: () => onOpen(order)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled) OrdersGroupTitle(title: l10n.ordersNow),
        for (final OrderSummary order in now) card(order),
        if (titled) OrdersGroupTitle(title: l10n.ordersEarlier),
        for (final OrderSummary order in earlier) card(order),
      ],
    );
  }
}
