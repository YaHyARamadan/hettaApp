import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_hold_button.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_reject_button.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/features/rider/presentation/shared/rider_order_text.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_offer_waiting.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:hetta/shared/presentation/widgets/work_card.dart';
import 'package:hetta/shared/presentation/widgets/work_kind_badge.dart';
import 'package:material_ui/material_ui.dart';

/// An order the rider can take, small enough to scan a list: the kind and
/// store, the customer and their rating, from where to where, how far, what
/// they earn, and "hold to take". A tap opens the whole order with its map.
class RiderOpenOrderCard extends StatelessWidget {
  const RiderOpenOrderCard({super.key, required this.order, this.kmToPickup});

  final StaffOrder order;

  /// Road km from the rider to the pickup, when their place is known.
  final double? kmToPickup;

  Future<void> _take(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    final bool taken = await RiderActionRunner.run(
      context,
      () => cubit.claim(order.id),
    );
    if (taken && context.mounted) await _open(context, RouteNames.riderActive);
  }

  /// Opens a page of the order; the board is read again on the way back,
  /// since the page may have taken, hidden or moved the order on.
  Future<void> _open(BuildContext context, String route) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    await context.pushNamed(route, pathParameters: {'orderId': order.id});
    if (!cubit.isClosed) await cubit.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    final double? toPickup = kmToPickup;
    final double? delivery = order.distanceKm;
    return WorkCard(
      badge: WorkKindBadge(kind: order.kind, imageUrl: order.storeImageUrl),
      title: RiderOrderText.title(l10n, order, lang),
      customerName: order.customerName,
      customerRating: order.customerRating,
      customerRatings: order.customerRatings,
      from: RiderOrderText.from(l10n, order, lang),
      to: order.addressText.isEmpty ? '—' : order.addressText,
      price: money(order.riderNetInPiasters),
      note: order.requestText,
      facts: [
        if (toPickup != null)
          (
            AppIcons.myLocation,
            l10n.workKmToPickup(toPickup.toStringAsFixed(1)),
          ),
        if (delivery != null)
          (AppIcons.route, l10n.workKmDelivery(delivery.toStringAsFixed(1))),
        (
          PaymentMethodText.icon(order.paymentMethod),
          l10n.workCollect(money(order.totalInPiasters)),
        ),
      ],
      onTap: () => _open(context, RouteNames.riderOrder),
      action: order.isMyPendingOffer
          ? RiderOfferWaiting(order: order)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppHoldButton(
                  label: l10n.riderHoldToTake(money(order.riderNetInPiasters)),
                  hint: l10n.riderHoldHint,
                  onConfirmed: () => _take(context),
                ),
                // A private order can be turned down from the list.
                if (order.isPrivate) RiderRejectButton(order: order),
              ],
            ),
    );
  }
}
