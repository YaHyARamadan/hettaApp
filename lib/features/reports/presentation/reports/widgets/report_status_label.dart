import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:material_ui/material_ui.dart';

extension ReportStatusLabel on ReportStatus {
  String label(AppLocalizations l10n) => switch (this) {
    ReportStatus.open => l10n.reportOpen,
    ReportStatus.inProgress => l10n.reportInProgress,
    ReportStatus.resolved => l10n.reportResolved,
  };

  Color get color => switch (this) {
    ReportStatus.open => AppColors.accent,
    ReportStatus.inProgress => AppColors.primaryDeep,
    ReportStatus.resolved => AppColors.success,
  };
}
