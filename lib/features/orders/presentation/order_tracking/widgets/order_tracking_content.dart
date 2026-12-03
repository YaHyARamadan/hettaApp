import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/assigning_rider_card.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/delivery_estimate_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/order_details_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/rider_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_hero.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_map_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_timeline.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded tracking screen: timeline, rider illustration, ETA, rider and
/// order details.
class OrderTrackingContent extends StatelessWidget {
  const OrderTrackingContent({super.key, required this.tracking});

  final OrderTracking tracking;

  Future<void> _callRider(BuildContext context, String phone) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!await ExternalLinks.call(phone) && context.mounted) {
      AppSnackBar.error(context, l10n.cannotOpenPhone);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
    children: [
      TrackingTimeline(status: tracking.status),
      const SizedBox(height: 8),
      if (tracking.map.isEmpty)
        const TrackingHero()
      else ...[
        const SizedBox(height: 8),
        TrackingMapCard(map: tracking.map),
        const SizedBox(height: 12),
      ],
      DeliveryEstimateCard(
        etaMinutes: tracking.etaMinutes,
        delivered: tracking.status == OrderStatus.delivered,
      ),
      if (tracking.rider case final rider?) ...[
        const SizedBox(height: 12),
        RiderCard(
          rider: rider,
          onCall: rider.phone.isEmpty
              ? null
              : () => _callRider(context, rider.phone),
        ),
      ] else if (tracking.status != OrderStatus.delivered &&
          tracking.status != OrderStatus.cancelled) ...[
        const SizedBox(height: 12),
        const AssigningRiderCard(),
      ],
      if (tracking.items.isNotEmpty) ...[
        const SizedBox(height: 12),
        OrderDetailsCard(orderId: tracking.orderId, items: tracking.items),
      ],
    ],
  );
}
