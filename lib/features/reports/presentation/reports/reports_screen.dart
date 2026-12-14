import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/theme/staff_look.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/reports/presentation/reports/cubit/reports_cubit.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/new_report_launcher.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/reports_view.dart';
import 'package:material_ui/material_ui.dart';

/// The reports list: the customer's own, or every report for customer
/// service. With [openNew] the new report sheet opens at once, for [orderId].
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, this.openNew = false, this.orderId});

  final bool openNew;
  final String? orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ReportsCubit>()..load(),
    child: AppRoleScope(
      look: StaffLook.of(getIt<AuthSession>().role),
      child: Stack(
        children: [
          const ReportsView(),
          if (openNew) NewReportLauncher(orderId: orderId),
        ],
      ),
    ),
  );
}
