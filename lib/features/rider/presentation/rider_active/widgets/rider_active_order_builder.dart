import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Builds with the rider's order [orderId] once it is read; nothing until
/// then or when it is not theirs.
class RiderActiveOrderBuilder extends StatelessWidget {
  const RiderActiveOrderBuilder({
    super.key,
    required this.orderId,
    required this.builder,
  });

  final String orderId;
  final Widget Function(BuildContext context, StaffOrder order) builder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RiderOrdersCubit, LoadState<RiderBoard>>(
        builder: (context, state) {
          final StaffOrder? order = switch (state) {
            Loaded<RiderBoard>(:final data) => data.byId(orderId),
            _ => null,
          };
          if (order == null || !order.isMine) return const SizedBox.shrink();
          return builder(context, order);
        },
      );
}
