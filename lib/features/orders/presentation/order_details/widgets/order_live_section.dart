import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_live_tracking.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';
import 'package:material_ui/material_ui.dart';

/// The live tracking on the order page, while the order is on its way.
/// Nothing shows before it loads or once the order is over: the rest of the
/// page still tells the order's story.
class OrderLiveSection extends StatelessWidget {
  const OrderLiveSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OrderTrackingCubit, OrderTrackingState>(
        builder: (BuildContext context, OrderTrackingState state) =>
            switch (state) {
              OrderTrackingLoaded(:final tracking)
                  when tracking.status.isActive =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OrderLiveTracking(tracking: tracking),
                ),
              _ => const SizedBox.shrink(),
            },
      );
}
