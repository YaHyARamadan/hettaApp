import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/extra_fee_card.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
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

  Future<void> _answerFee(BuildContext context, bool accept) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final failure = await context.read<OrderTrackingCubit>().respondToFee(
      orderId: tracking.orderId,
      languageCode: Localizations.localeOf(context).languageCode,
      accept: accept,
    );
    if (failure != null && context.mounted) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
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
      if (tracking.extraFeeStatus == ExtraFeeStatus.proposed) ...[
        const SizedBox(height: 12),
        ExtraFeeCard(
          feeInPiasters: tracking.extraFeeInPiasters,
          onAnswer: (accept) => _answerFee(context, accept),
        ),
      ],
      if (tracking.rider case final rider?) ...[
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.pushNamed(
            RouteNames.orderChat,
            pathParameters: {'orderId': tracking.orderId},
          ),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: Text(AppLocalizations.of(context).chatWithRider),
        ),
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
