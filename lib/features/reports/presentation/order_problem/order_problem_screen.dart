import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_cubit.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/order_problem_view.dart';
import 'package:material_ui/material_ui.dart';

/// "Problem with my order": opened from the order, so its number is fixed.
/// What the customer writes, a photo, and the server adds their details.
class OrderProblemScreen extends StatelessWidget {
  const OrderProblemScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<OrderProblemCubit>(
    create: (_) => getIt<OrderProblemCubit>(),
    child: OrderProblemView(orderId: orderId),
  );
}
