import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_order_card.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The open orders ([mine] false) or the rider's active deliveries.
class RiderOrdersList extends StatelessWidget {
  const RiderOrdersList({super.key, required this.mine});

  final bool mine;

  List<StaffOrder> _pick(List<StaffOrder> all) => [
    for (final StaffOrder order in all)
      if (mine
          ? order.assignedToMe && order.status != OrderStatus.cancelled
          : !order.hasRider)
        order,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          BlocBuilder<RiderOrdersCubit, LoadState<List<StaffOrder>>>(
            builder: (context, state) => AppLoadStateView<List<StaffOrder>>(
              state: state,
              loading: const SkeletonBox(
                height: 160,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              onRetry: cubit.load,
              isEmpty: (all) => _pick(all).isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.delivery,
                message: mine ? l10n.riderNoMine : l10n.riderNoAvailable,
              ),
              builder: (all) => Column(
                children: [
                  for (final StaffOrder order in _pick(all))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: RiderOrderCard(order: order),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
