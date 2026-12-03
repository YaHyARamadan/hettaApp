import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/report_status_label.dart';
import 'package:material_ui/material_ui.dart';

class ReportTile extends StatelessWidget {
  const ReportTile({super.key, required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurfaceCard(
        onTap: onTap,
        borderRadius: 16,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.subject,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    [
                      if (report.customerName.isNotEmpty) report.customerName,
                      if (report.orderId != null)
                        l10n.orderDetailsOrderNumber(report.orderId!),
                      Formatters.formatDateTime(report.updatedAt),
                    ].join(' · '),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              report.status.label(l10n),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w800,
                color: report.status.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
