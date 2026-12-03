import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/accept_order_sheet.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Take an open order; for an own order: call, directions and the next
/// step (picked up, then delivered).
class RiderOrderActions extends StatelessWidget {
  const RiderOrderActions({super.key, required this.order});

  final StaffOrder order;

  Future<void> _run(
    BuildContext context,
    Future<Failure?> Function() action,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Failure? failure = await action();
    if (failure != null && context.mounted) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  Future<void> _open(BuildContext context, Future<bool> opening) async {
    final String message = AppLocalizations.of(context).staffCouldNotOpen;
    if (!await opening && context.mounted) {
      AppSnackBar.error(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    if (!order.assignedToMe) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _run(context, () => cubit.reject(order.id)),
              child: Text(l10n.riderReject),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: AppButton(
              label: l10n.riderClaim,
              trailingIcon: AppIcons.check,
              onPressed: () async {
                final int? fee = await AcceptOrderSheet.show(context);
                if (fee == null || !context.mounted) return;
                await _run(
                  context,
                  () => cubit.claim(order.id, extraFeeInPiasters: fee),
                );
              },
            ),
          ),
        ],
      );
    }
    final bool onTheWay = order.status == OrderStatus.onTheWay;
    final bool done = order.status == OrderStatus.delivered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (order.customerPhone.isNotEmpty)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _open(context, ExternalLinks.call(order.customerPhone)),
                  icon: const Icon(AppIcons.call),
                  label: Text(l10n.riderCallCustomer),
                ),
              ),
            if (order.customerPhone.isNotEmpty) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _open(
                  context,
                  ExternalLinks.directions(
                    latitude: order.latitude,
                    longitude: order.longitude,
                    address: order.addressText,
                  ),
                ),
                icon: const Icon(AppIcons.location),
                label: Text(l10n.riderDirections),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.pushNamed(
            RouteNames.orderChat,
            pathParameters: {'orderId': order.id},
          ),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: Text(l10n.chatWithCustomer),
        ),
        if (order.awaitingFeeAnswer) ...[
          const SizedBox(height: 8),
          Text(
            l10n.riderWaitingFee(
              Formatters.formatPiasters(
                order.extraFeeInPiasters,
                Localizations.localeOf(context).languageCode,
              ),
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
        if (order.hasPickup && !onTheWay && !done) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _open(
              context,
              ExternalLinks.directions(
                latitude: order.pickupLatitude,
                longitude: order.pickupLongitude,
              ),
            ),
            icon: const Icon(AppIcons.storefront),
            label: Text(l10n.riderDirectionsToShop),
          ),
        ],
        if (!done && !order.awaitingFeeAnswer) ...[
          const SizedBox(height: 8),
          AppButton(
            label: onTheWay ? l10n.riderDelivered : l10n.riderPickedUp,
            trailingIcon: AppIcons.check,
            onPressed: () => _run(
              context,
              () => onTheWay ? cubit.deliver(order.id) : cubit.pickUp(order.id),
            ),
          ),
        ],
      ],
    );
  }
}
