import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/order_card.dart';
import 'package:material_ui/material_ui.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({super.key, required this.orders, required this.onOpen});

  final List<OrderSummary> orders;
  final ValueChanged<OrderSummary> onOpen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final OrderSummary order in orders)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OrderCard(order: order, onTap: () => onOpen(order)),
        ),
    ],
  );
}
