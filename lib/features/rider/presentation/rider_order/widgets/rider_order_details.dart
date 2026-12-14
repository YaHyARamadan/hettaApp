import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_head.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_map.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_order_items_list.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_order_money.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_order_route.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_note.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_section_title.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Everything about an order before taking it, top to bottom: the map,
/// who it is for, the way, the money, the customer's words and the items.
class RiderOrderDetails extends StatelessWidget {
  const RiderOrderDetails({
    super.key,
    required this.order,
    this.kmToPickup,
    this.here,
  });

  final StaffOrder order;
  final double? kmToPickup;
  final GeoPoint? here;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        RiderOrderMap(order: order, here: here),
        const SizedBox(height: 12),
        RiderOrderHead(order: order, kmToPickup: kmToPickup),
        const SizedBox(height: 12),
        AppSurfaceCard(child: RiderOrderRoute(order: order)),
        const SizedBox(height: 12),
        AppSurfaceCard(
          padding: const EdgeInsets.all(8),
          child: RiderOrderMoney(order: order),
        ),
        if (order.requestText.isNotEmpty) ...[
          RiderSectionTitle(title: l10n.riderCustomerWrote),
          RiderNote(icon: AppIcons.chat, text: order.requestText),
        ],
        if (order.items.isNotEmpty) ...[
          RiderSectionTitle(title: l10n.riderItemsTitle(order.itemCount)),
          AppSurfaceCard(child: RiderOrderItemsList(items: order.items)),
        ],
      ],
    );
  }
}
