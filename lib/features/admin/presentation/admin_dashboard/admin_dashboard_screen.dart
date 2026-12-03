import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_activity_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_offers_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_orders_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_products_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_team_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/promos_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_dashboard_view.dart';
import 'package:material_ui/material_ui.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<AdminOrdersCubit>()..load()),
      BlocProvider(create: (_) => getIt<AdminProductsCubit>()..load()),
      BlocProvider(create: (_) => getIt<AdminOffersCubit>()..load()),
      BlocProvider(create: (_) => getIt<PromosCubit>()..load()),
      BlocProvider(create: (_) => getIt<AdminTeamCubit>()..load()),
      BlocProvider(create: (_) => getIt<AdminActivityCubit>()..load()),
    ],
    child: const AdminDashboardView(),
  );
}
