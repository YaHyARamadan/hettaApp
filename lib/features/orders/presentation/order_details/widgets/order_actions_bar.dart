import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/cancel_order_button.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/rate_order_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The actions for the order's status: cancel it before the shop starts,
/// and reorder or rate it afterwards.
class OrderActionsBar extends StatelessWidget {
  const OrderActionsBar({super.key, required this.state});

  final OrderDetailsLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderDetailsCubit cubit = context.read<OrderDetailsCubit>();
    final OrderStatus status = state.details.status;

    // The live tracking is on the page itself; only cancelling is left
    // while the shop has not started.
    if (status.isActive) {
      return status.canCancel
          ? AppBottomActionBar(child: CancelOrderButton(enabled: !state.isBusy))
          : const SizedBox.shrink();
    }

    final bool canRate =
        status == OrderStatus.delivered && state.details.rating == null;
    return AppBottomActionBar(
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: state.isBusy
                  ? null
                  : () => cubit.reorder(
                      Localizations.localeOf(context).languageCode,
                    ),
              icon: const Icon(AppIcons.reorder),
              label: Text(l10n.orderReorder),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onSurface,
                minimumSize: const Size.fromHeight(56),
                shape: const StadiumBorder(),
                side: BorderSide(color: AppColors.onSurface, width: 1.5),
                textStyle: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (canRate) ...[
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: state.isBusy
                    ? null
                    : () => RateOrderSheet.show(context, onSubmit: cubit.rate),
                icon: const Icon(AppIcons.rate),
                label: Text(l10n.orderRate),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.action,
                  foregroundColor: AppColors.onAction,
                  minimumSize: const Size.fromHeight(56),
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
