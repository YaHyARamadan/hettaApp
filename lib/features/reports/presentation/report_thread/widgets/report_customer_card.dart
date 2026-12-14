import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/report_compensation_actions.dart';
import 'package:material_ui/material_ui.dart';

/// For customer service, above the thread: who reported it, how to reach
/// them, and how to make it right.
class ReportCustomerCard extends StatelessWidget {
  const ReportCustomerCard({
    super.key,
    required this.report,
    required this.state,
  });

  final Report report;
  final ReportThreadState state;

  Future<void> _call(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!await ExternalLinks.call(report.customerPhone) && context.mounted) {
      AppSnackBar.error(context, l10n.cannotOpenPhone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String details = [
      if (report.customerPhone.isNotEmpty) report.customerPhone,
      if (report.customerEmail.isNotEmpty) report.customerEmail,
      if (report.orderId case final String id?) '#$id',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(AppIcons.profile, color: AppColors.onSurface),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.customerName.isEmpty
                            ? l10n.reportCustomer
                            : report.customerName,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      if (details.isNotEmpty)
                        Text(
                          details,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.ink500,
                          ),
                        ),
                    ],
                  ),
                ),
                if (report.customerPhone.isNotEmpty)
                  IconButton.filledTonal(
                    tooltip: l10n.reportCallCustomer,
                    onPressed: () => _call(context),
                    icon: const Icon(AppIcons.phone),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ReportCompensationActions(state: state),
          ],
        ),
      ),
    );
  }
}
