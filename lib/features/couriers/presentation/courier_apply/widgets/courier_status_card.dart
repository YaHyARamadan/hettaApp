import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:material_ui/material_ui.dart';

/// Where the application stands: under review, or approved.
class CourierStatusCard extends StatelessWidget {
  const CourierStatusCard({super.key, required this.application});

  final CourierApplication application;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool approved =
        application.status == CourierApplicationStatus.approved;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          AppIconCircle(
            icon: approved ? AppIcons.successCheck : AppIcons.underReview,
            size: 72,
            iconSize: 40,
          ),
          const SizedBox(height: 16),
          Text(
            approved ? l10n.courierApprovedTitle : l10n.courierPendingTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            approved ? l10n.courierApprovedBody : l10n.courierPendingBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.ink700),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CourierText.vehicleIcon(application.vehicle),
                size: 18,
                color: AppColors.ink500,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.courierDeliversBy(
                  CourierText.vehicle(l10n, application.vehicle),
                ),
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
