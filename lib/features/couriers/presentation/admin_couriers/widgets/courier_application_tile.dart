import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/courier_status_chip.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:material_ui/material_ui.dart';

/// One application: who, how they deliver, where from, and when it came.
class CourierApplicationTile extends StatelessWidget {
  const CourierApplicationTile({
    super.key,
    required this.application,
    required this.onTap,
  });

  final CourierApplication application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle meta = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppSurfaceCard(
        onTap: onTap,
        borderRadius: 16,
        child: Row(
          children: [
            AppIconCircle(
              icon: CourierText.vehicleIcon(application.vehicle),
              size: 44,
              iconSize: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    [
                      CourierText.vehicle(l10n, application.vehicle),
                      application.city,
                      l10n.courierAgeYears('${application.age}'),
                      if (application.isStudent) l10n.courierStudentTag,
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: meta,
                  ),
                  Text(
                    Formatters.formatDateTime(application.createdAt),
                    style: meta,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CourierStatusChip(status: application.status),
          ],
        ),
      ),
    );
  }
}
