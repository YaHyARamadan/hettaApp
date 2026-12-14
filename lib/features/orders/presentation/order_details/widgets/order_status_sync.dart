import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';
import 'package:material_ui/material_ui.dart';

/// Re-reads the order when the live tracking sees it move on (delivered,
/// cancelled, or a new total), so the details and actions follow it.
class OrderStatusSync extends StatelessWidget {
  const OrderStatusSync({
    super.key,
    required this.orderId,
    required this.child,
  });

  final String orderId;
  final Widget child;

  bool _moved(
    BuildContext context,
    OrderTrackingState previous,
    OrderTrackingState current,
  ) {
    if (current is! OrderTrackingLoaded) return false;
    final OrderDetailsState details = context.read<OrderDetailsCubit>().state;
    if (details is! OrderDetailsLoaded) return false;
    if (details.details.status != current.tracking.status) return true;
    // A fee or a new total was answered, the rider moved on, or a private
    // order's receipt came in: the totals may have changed.
    return previous is OrderTrackingLoaded &&
        (previous.tracking.priceChange != current.tracking.priceChange ||
            previous.tracking.extraFeeStatus !=
                current.tracking.extraFeeStatus ||
            previous.tracking.riderStep != current.tracking.riderStep ||
            previous.tracking.totalInPiasters !=
                current.tracking.totalInPiasters);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<OrderTrackingCubit, OrderTrackingState>(
        listenWhen: (previous, current) => _moved(context, previous, current),
        listener: (context, _) =>
            context.read<OrderDetailsCubit>().load(orderId, silent: true),
        child: child,
      );
}
