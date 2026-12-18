import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/open_request_card.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_open_order_card.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_note.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Everything the rider can take now in one list, newest first: store
/// orders and "order anything" requests, told apart by the icon on each
/// card (a restaurant, a market, a parcel).
class RiderAvailableSection extends StatelessWidget {
  const RiderAvailableSection({super.key});

  static List<(DateTime, Widget)> _cards(
    RiderBoard board,
    List<CustomRequest> requests,
  ) => [
    for (final StaffOrder order in board.available)
      (
        order.createdAt,
        RiderOpenOrderCard(
          key: ValueKey('order-${order.id}'),
          order: order,
          kmToPickup: board.kmToPickup(order),
        ),
      ),
    for (final CustomRequest request in requests)
      (
        request.createdAt,
        OpenRequestCard(
          key: ValueKey('request-${request.id}'),
          request: request,
        ),
      ),
  ]..sort((a, b) => b.$1.compareTo(a.$1));

  @override
  Widget build(BuildContext context) {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    final LoadState<List<CustomRequest>> requestsState = context
        .watch<OpenRequestsCubit>()
        .state;
    final List<CustomRequest> requests = switch (requestsState) {
      Loaded<List<CustomRequest>>(:final data) => data,
      _ => const [],
    };
    return BlocBuilder<RiderOrdersCubit, LoadState<RiderBoard>>(
      builder: (context, state) => AppLoadStateView<RiderBoard>(
        state: state,
        loading: const SkeletonBox(
          height: 180,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        onRetry: cubit.load,
        isEmpty: (board) => board.available.isEmpty && requests.isEmpty,
        empty: RiderNote(
          icon: AppIcons.delivery,
          text: AppLocalizations.of(context).riderNoAvailable,
        ),
        builder: (board) => Column(
          children: [
            for (final (int i, (DateTime _, Widget card)) in _cards(
              board,
              requests,
            ).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppStaggerIn(index: i, child: card),
              ),
          ],
        ),
      ),
    );
  }
}
