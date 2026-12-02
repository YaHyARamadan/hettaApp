import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_items_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_number_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_rating_note.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_status_banner.dart';
import 'package:material_ui/material_ui.dart';

const String _riderAsset = 'assets/images/delivery_mann.png';

/// The order's scrolling content: status, number, items and totals.
class OrderDetailsContent extends StatelessWidget {
  const OrderDetailsContent({super.key, required this.details});

  final OrderDetails details;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
    children: [
      Image.asset(_riderAsset, height: 160, excludeFromSemantics: true),
      const SizedBox(height: 8),
      OrderStatusBanner(status: details.status, createdAt: details.createdAt),
      const SizedBox(height: 12),
      OrderNumberCard(orderId: details.id, createdAt: details.createdAt),
      const SizedBox(height: 12),
      OrderItemsCard(details: details),
      if (details.rating case final int stars) ...[
        const SizedBox(height: 12),
        OrderRatingNote(stars: stars),
      ],
    ],
  );
}
