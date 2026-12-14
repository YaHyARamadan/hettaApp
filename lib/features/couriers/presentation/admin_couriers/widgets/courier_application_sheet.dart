import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/courier_paper_thumb.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/courier_status_chip.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:material_ui/material_ui.dart';

/// Everything an application says, its papers, and, while it waits, the
/// two answers. Returns true to approve, false to reject, null to close.
class CourierApplicationSheet extends StatelessWidget {
  const CourierApplicationSheet({
    super.key,
    required this.application,
    required this.link,
  });

  final CourierApplication application;
  final Future<String?> Function(String path) link;

  static Future<bool?> show(
    BuildContext context, {
    required CourierApplication application,
    required Future<String?> Function(String path) link,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        CourierApplicationSheet(application: application, link: link),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CourierApplication a = application;
    final TextStyle line = AppTextStyles.body.copyWith(
      color: AppColors.onSurface,
    );
    final List<CourierPaper> papers = [
      for (final CourierPaper paper in CourierPaper.values)
        if (a.papers.containsKey(paper)) paper,
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.fullName,
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              CourierStatusChip(status: a.status),
            ],
          ),
          const SizedBox(height: 8),
          for (final (IconData icon, String text) in [
            (
              CourierText.vehicleIcon(a.vehicle),
              CourierText.vehicle(l10n, a.vehicle),
            ),
            (AppIcons.phone, a.phone),
            if (a.email.isNotEmpty) (AppIcons.mail, a.email),
            (AppIcons.location, '${a.address} · ${a.city}'),
            (
              AppIcons.person,
              [
                l10n.courierAgeYears('${a.age}'),
                if (a.isStudent) l10n.courierStudentTag,
              ].join(' · '),
            ),
            (AppIcons.timer, Formatters.formatDateTime(a.createdAt)),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.ink500),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text, style: line)),
                ],
              ),
            ),
          if (a.rejectReason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.courierRejectedReason(a.rejectReason), style: line),
          ],
          AppSectionHeader(title: l10n.courierPapersTitle),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              for (final CourierPaper paper in papers)
                CourierPaperThumb(
                  label: CourierText.paper(l10n, paper),
                  path: a.papers[paper]!,
                  link: link,
                ),
            ],
          ),
          if (a.isPending) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      // As big as the approve button beside it.
                      textStyle: AppTextStyles.title,
                      foregroundColor: AppColors.readableOn(
                        AppColors.surface,
                        AppColors.error,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l10n.courierReject),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: l10n.courierApprove,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
