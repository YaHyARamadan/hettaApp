import 'package:hetta/features/orders/presentation/order_tracking/widgets/order_tracking_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:material_ui/material_ui.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId, this.cubit});

  final String orderId;

  /// Injected in tests; the app resolves the cubit from get_it.
  final OrderTrackingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<OrderTrackingCubit>(
      create: (_) =>
          (cubit ?? getIt<OrderTrackingCubit>())
            ..load(orderId: orderId, languageCode: languageCode),
      child: OrderTrackingView(orderId: orderId),
    );
  }
}
