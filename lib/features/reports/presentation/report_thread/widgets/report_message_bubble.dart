import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:material_ui/material_ui.dart';

class ReportMessageBubble extends StatelessWidget {
  const ReportMessageBubble({super.key, required this.message});

  final ReportMessage message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mine = message.isMine;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? AppColors.action : AppColors.surfaceCream,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.fromStaff && !mine)
              Text(
                l10n.reportStaffReply,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            if (message.photoUrl case final String url?) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AppNetworkImage(
                  source: url,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              message.body,
              style: AppTextStyles.body.copyWith(
                color: mine ? AppColors.onAction : AppColors.onSurface,
              ),
            ),
            Text(
              Formatters.formatDateTime(message.sentAt),
              style: AppTextStyles.caption.copyWith(
                fontSize: 10,
                color: (mine ? AppColors.onAction : AppColors.onSurface)
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
