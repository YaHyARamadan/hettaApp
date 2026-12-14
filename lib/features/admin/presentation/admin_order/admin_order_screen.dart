import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/admin/presentation/admin_order/cubit/admin_order_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/admin_order_view.dart';
import 'package:material_ui/material_ui.dart';

/// One order as the admin checks it: who, what, the money, the chat and
/// the timeline, with the controls to step in.
class AdminOrderScreen extends StatelessWidget {
  const AdminOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AdminOrderCubit>(param1: orderId)..load(),
    child: const AppRoleScope(look: AppRoleLook.admin, child: AdminOrderView()),
  );
}
