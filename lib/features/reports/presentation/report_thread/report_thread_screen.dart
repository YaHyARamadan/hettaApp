import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/theme/staff_look.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/report_thread_view.dart';
import 'package:material_ui/material_ui.dart';

class ReportThreadScreen extends StatelessWidget {
  const ReportThreadScreen({super.key, required this.reportId, this.report});

  final String reportId;
  final Report? report;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ReportThreadCubit>()
      ..open(
        reportId,
        report?.status ?? ReportStatus.open,
        decided: report?.decided ?? false,
        creditGivenInPiasters: report?.creditGivenInPiasters ?? 0,
        codeGiven: report?.codeGiven ?? '',
      ),
    child: AppRoleScope(
      look: StaffLook.of(getIt<AuthSession>().role),
      child: ReportThreadView(
        subject: report?.subject ?? '#$reportId',
        report: report,
      ),
    ),
  );
}
