import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/assigning_rider_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/delivery_estimate_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/extra_fee_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/price_change_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/rider_card.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_hero.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_map_section.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_progress_card.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:material_ui/material_ui.dart';

/// The live part of an order that is still on its way: the map, the steps,
/// the time left, a fee to answer, and the rider.
class OrderLiveTracking extends StatelessWidget {
  const OrderLiveTracking({super.key, required this.tracking});

  final OrderTracking tracking;

  static const Widget _gap = SizedBox(height: 12);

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
      priceChangeId: tracking.priceChange?.id,
    );
    if (failure != null && context.mounted) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (tracking.map.isEmpty)
        const TrackingHero()
      else ...[
        TrackingMapSection(map: tracking.map, riderStep: tracking.riderStep),
        _gap,
      ],
      TrackingProgressCard(tracking: tracking),
      _gap,
      DeliveryEstimateCard(etaMinutes: tracking.etaMinutes, delivered: false),
      if (tracking.priceChange case final price?) ...[
        _gap,
        PriceChangeCard(
          price: price,
          onAnswer: (accept) => _answerFee(context, accept),
        ),
      ] else if (tracking.extraFeeStatus == ExtraFeeStatus.proposed) ...[
        _gap,
        ExtraFeeCard(
          feeInPiasters: tracking.extraFeeInPiasters,
          onAnswer: (accept) => _answerFee(context, accept),
        ),
      ],
      _gap,
      if (tracking.rider case final rider?) ...[
        RiderCard(
          rider: rider,
          onCall: rider.phone.isEmpty
              ? null
              : () => _callRider(context, rider.phone),
        ),
        _gap,
        OutlinedButton.icon(
          onPressed: () => context.pushNamed(
            RouteNames.orderChat,
            pathParameters: {'orderId': tracking.orderId},
          ),
          icon: const Icon(AppIcons.chat),
          label: Text(AppLocalizations.of(context).chatWithRider),
        ),
      ] else
        const AssigningRiderCard(),
    ],
  );
}
