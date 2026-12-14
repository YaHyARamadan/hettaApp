import 'package:hetta/features/orders/presentation/order_details/widgets/order_details_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/rate_prompt_listener.dart';
import 'package:material_ui/material_ui.dart';

/// One order, with its live tracking while it is on its way. With [askRating] (from the "rate your rider" notification)
/// the stars open as soon as the delivered order loads.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.askRating = false,
  });

  final String orderId;
  final bool askRating;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return MultiBlocProvider(
      providers: [
        BlocProvider<OrderDetailsCubit>(
          create: (_) => getIt<OrderDetailsCubit>()..load(orderId),
        ),
        // Not lazy: the live tracking loads alongside the order.
        BlocProvider<OrderTrackingCubit>(
          lazy: false,
          create: (_) =>
              getIt<OrderTrackingCubit>()
                ..load(orderId: orderId, languageCode: languageCode),
        ),
      ],
      child: askRating
          ? RatePromptListener(child: OrderDetailsView(orderId: orderId))
          : OrderDetailsView(orderId: orderId),
    );
  }
}
