import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/money_report_summary.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/report_customer_card.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/report_message_bubble.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/report_reply_bar.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/report_status_label.dart';
import 'package:material_ui/material_ui.dart';

/// The thread with the status menu (the server only lets staff change it).
class ReportThreadView extends StatelessWidget {
  const ReportThreadView({super.key, required this.subject, this.report});

  final String subject;

  /// The report from the list; a money report shows its summary on top,
  /// and customer service sees who reported it and can make it right.
  final Report? report;

  static bool get _isStaff => switch (getIt<AuthSession>().role) {
    'admin' || 'support' => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ReportThreadCubit cubit = context.read<ReportThreadCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppRoleBackground(
        child: BlocBuilder<ReportThreadCubit, ReportThreadState>(
          builder: (context, state) => Column(
            children: [
              AppBackHeader(
                title: subject,
                trailing: PopupMenuButton<ReportStatus>(
                  tooltip: l10n.reportChangeStatus,
                  onSelected: cubit.setStatus,
                  icon: Icon(Icons.flag_rounded, color: state.status.color),
                  itemBuilder: (_) => [
                    for (final ReportStatus status in ReportStatus.values)
                      PopupMenuItem(
                        value: status,
                        child: Text(status.label(l10n)),
                      ),
                  ],
                ),
              ),
              if (report case final Report money? when money.isMoney)
                MoneyReportSummary(report: money, state: state)
              else if (report case final Report shown? when _isStaff)
                ReportCustomerCard(report: shown, state: state),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) => ReportMessageBubble(
                          message:
                              state.messages[state.messages.length - 1 - index],
                        ),
                      ),
              ),
              const ReportReplyBar(),
            ],
          ),
        ),
      ),
    );
  }
}
