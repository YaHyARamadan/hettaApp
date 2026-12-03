import 'package:hetta/features/orders/presentation/orders/widgets/orders_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The orders tab: the user's orders with a status filter.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OrdersCubit>(
    create: (_) => getIt<OrdersCubit>()..load(),
    child: const OrdersView(),
  );
}
