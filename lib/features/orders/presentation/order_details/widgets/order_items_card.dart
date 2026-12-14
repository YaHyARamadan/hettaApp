import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_price_summary.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_line_tile.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_pending_price.dart';
import 'package:material_ui/material_ui.dart';

/// "Items (2)", each line, and the price summary.
class OrderItemsCard extends StatelessWidget {
  const OrderItemsCard({super.key, required this.details});

  final OrderDetails details;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    child: Column(
      children: [
        AppSectionHeader(
          title: AppLocalizations.of(context)
              .orderDetailsItems(details.lines.length),
        ),
        for (final OrderLine line in details.lines) OrderLineTile(line: line),
        const Divider(height: 24),
        if (details.purchasePending)
          OrderPendingPrice(details: details)
        else
          AppPriceSummary(
            subtotalInPiasters: details.subtotalInPiasters,
            deliveryFeeInPiasters: details.deliveryFeeInPiasters,
            discountInPiasters: details.discountInPiasters,
            totalInPiasters: details.totalInPiasters,
          ),
      ],
    ),
  );
}
