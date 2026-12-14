import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:material_ui/material_ui.dart';

/// Waiting, approved or rejected, as a small tinted pill.
class CourierStatusChip extends StatelessWidget {
  const CourierStatusChip({super.key, required this.status});

  final CourierApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final Color tint = switch (status) {
      CourierApplicationStatus.pending => AppColors.warning,
      CourierApplicationStatus.approved => AppColors.success,
      CourierApplicationStatus.rejected => AppColors.error,
    };
    final Color fill = AppColors.tintFill(tint, alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        CourierText.status(AppLocalizations.of(context), status),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.readableOn(fill, tint),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
