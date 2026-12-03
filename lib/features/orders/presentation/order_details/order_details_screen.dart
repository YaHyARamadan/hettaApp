import 'package:hetta/features/orders/presentation/order_details/widgets/order_details_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:material_ui/material_ui.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<OrderDetailsCubit>(
    create: (_) => getIt<OrderDetailsCubit>()..load(orderId),
    child: OrderDetailsView(orderId: orderId),
  );
}
