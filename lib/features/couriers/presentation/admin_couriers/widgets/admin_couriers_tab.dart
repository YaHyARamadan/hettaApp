import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/cubit/admin_couriers_cubit.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/admin_couriers_view.dart';
import 'package:material_ui/material_ui.dart';

/// The admin's partner applications section: its cubit lives as long as
/// the tab.
class AdminCouriersTab extends StatelessWidget {
  const AdminCouriersTab({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AdminCouriersCubit>()..load(),
    child: const AdminCouriersView(),
  );
}
