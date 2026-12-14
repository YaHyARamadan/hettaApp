import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_view.dart';
import 'package:material_ui/material_ui.dart';

/// One order the rider can take, on a page of its own: the map, the
/// customer, the money and what to buy, with "hold to take" at the bottom.
class RiderOrderScreen extends StatelessWidget {
  const RiderOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RiderOrdersCubit>()..load(),
    child: AppRoleScope(
      look: AppRoleLook.rider,
      child: RiderOrderView(orderId: orderId),
    ),
  );
}
