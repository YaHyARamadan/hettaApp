import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_hold_button.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_raise_sheet.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_offer_waiting.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The order page's actions, pinned to the thumb zone: hold to take it,
/// ask a higher price or hide it. While the customer weighs the rider's
/// price it shows the countdown; once the order is theirs, a way in.
class RiderOrderBar extends StatelessWidget {
  const RiderOrderBar({super.key, required this.order});

  final StaffOrder order;

  void _openActive(BuildContext context) => context.pushReplacementNamed(
    RouteNames.riderActive,
    pathParameters: {'orderId': order.id},
  );

  Future<void> _take(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    if (await RiderActionRunner.run(context, () => cubit.claim(order.id)) &&
        context.mounted) {
      _openActive(context);
    }
  }

  Future<void> _raise(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    final int? raise = await RiderRaiseSheet.show(context, order);
    if (raise == null || !context.mounted) return;
    await RiderActionRunner.run(context, () => cubit.offerPrice(order, raise));
  }

  Future<void> _hide(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    if (await RiderActionRunner.run(context, () => cubit.reject(order.id)) &&
        context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final ButtonStyle light = TextButton.styleFrom(
      foregroundColor: AppColors.ink900,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: order.isMine
              ? AppButton(
                  label: l10n.riderOpenOrder,
                  onPressed: () => _openActive(context),
                )
              : order.isMyPendingOffer
              ? RiderOfferWaiting(order: order)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppHoldButton(
                      label: l10n.riderHoldToTake(
                        Formatters.formatPiasters(
                          order.riderNetInPiasters,
                          lang,
                        ),
                      ),
                      hint: l10n.riderHoldHint,
                      onConfirmed: () => _take(context),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            style: light,
                            onPressed: () => _raise(context),
                            icon: const Icon(AppIcons.cash),
                            label: Text(l10n.riderAskHigher),
                          ),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            style: light,
                            onPressed: () => _hide(context),
                            icon: const Icon(AppIcons.close),
                            label: Text(l10n.riderNotForMe),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
