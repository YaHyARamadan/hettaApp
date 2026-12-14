import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_summary_row.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/evidence_report/widgets/evidence_report_sheet.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/money_decision_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// A money report's facts above its thread: the rider, the amount claimed
/// and the decision. Staff open the order chat (the evidence) from here,
/// and the admin decides.
class MoneyReportSummary extends StatelessWidget {
  const MoneyReportSummary({
    super.key,
    required this.report,
    required this.state,
  });

  final Report report;
  final ReportThreadState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final String role = getIt<AuthSession>().role;
    final bool staff = role == 'admin' || role == 'support';
    final bool decided = state.decided || report.decided;
    String money(int? piasters) =>
        piasters == null ? '—' : Formatters.formatPiasters(piasters, language);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(AppIcons.report, color: AppColors.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    decided ? l10n.moneyReportDecided : l10n.moneyReportWaiting,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppSummaryRow(
              label: l10n.moneyReportRider,
              value: [
                if (report.riderName.isNotEmpty) report.riderName,
                if (report.riderPhone.isNotEmpty) report.riderPhone,
              ].join(' · '),
            ),
            AppSummaryRow(
              label: l10n.moneyReportClaimed,
              value: money(report.claimedInPiasters),
            ),
            if (decided && report.refundInPiasters != null)
              AppSummaryRow(
                label: l10n.moneyReportRefund,
                value: money(report.refundInPiasters),
                emphasized: true,
              ),
            if (staff) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (report.orderId case final String orderId?)
                    OutlinedButton.icon(
                      onPressed: () => context.pushNamed(
                        RouteNames.orderChat,
                        pathParameters: {'orderId': orderId},
                      ),
                      icon: const Icon(AppIcons.chat),
                      label: Text(l10n.moneyReportOpenChat),
                    ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        EvidenceReportSheet.show(context, report.id),
                    icon: const Icon(AppIcons.copy),
                    label: Text(l10n.evidenceReportOpen),
                  ),
                  if (role == 'admin' && !decided)
                    FilledButton.icon(
                      onPressed: state.isDeciding
                          ? null
                          : () => MoneyDecisionSheet.show(context, report),
                      icon: const Icon(AppIcons.decide),
                      label: Text(l10n.moneyReportDecide),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
