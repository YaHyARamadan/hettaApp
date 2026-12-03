import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/cancel_order_button.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/rate_order_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The actions for the order's status: track it while it's active, and
/// reorder or rate it afterwards.
class OrderActionsBar extends StatelessWidget {
  const OrderActionsBar({super.key, required this.state});

  final OrderDetailsLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderDetailsCubit cubit = context.read<OrderDetailsCubit>();
    final OrderStatus status = state.details.status;

    if (status.isActive) {
      return AppBottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: l10n.orderPlacedTrack,
              trailingIcon: AppIcons.arrowForward,
              onPressed: () => context.pushNamed(
                RouteNames.orderTracking,
                pathParameters: {'orderId': state.details.id},
              ),
            ),
            if (status.canCancel) CancelOrderButton(enabled: !state.isBusy),
          ],
        ),
      );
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
                side: const BorderSide(color: AppColors.onSurface, width: 1.5),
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
                  backgroundColor: AppColors.onSurface,
                  foregroundColor: AppColors.onSecondary,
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
