import 'package:hetta/core/widgets/app_support_link.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_delivery_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_items_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_live_section.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_number_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_rating_note.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_receipt_card.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_status_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The whole order on one page: while it is on its way the live tracking
/// leads, then its number, where it goes and how it is paid, the items with
/// every price, and help.
class OrderDetailsContent extends StatelessWidget {
  const OrderDetailsContent({super.key, required this.details});

  final OrderDetails details;

  static const Widget _gap = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
    children: [
      if (details.status.isActive)
        const OrderLiveSection()
      else ...[
        OrderStatusBanner(status: details.status, createdAt: details.createdAt),
        _gap,
      ],
      OrderNumberCard(orderId: details.id, createdAt: details.createdAt),
      _gap,
      OrderDeliveryCard(details: details),
      _gap,
      OrderItemsCard(details: details),
      if (details.receiptUrl case final String receipt?) ...[
        _gap,
        OrderReceiptCard(url: receipt),
      ],
      if (details.rating case final int stars) ...[
        _gap,
        OrderRatingNote(stars: stars),
      ],
      _gap,
      AppSupportLink(orderId: details.id),
    ],
  );
}
