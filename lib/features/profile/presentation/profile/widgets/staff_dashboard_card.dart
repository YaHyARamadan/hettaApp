import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// For admins and riders: the way into their dashboard.
class StaffDashboardCard extends StatelessWidget {
  const StaffDashboardCard({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool admin = role == UserRole.admin;
    final bool support = role == UserRole.support;
    return AppSurfaceCard(
      borderRadius: 16,
      color: AppColors.onSurface,
      onTap: () => context.pushNamed(
        admin
            ? RouteNames.admin
            : support
            ? RouteNames.reports
            : RouteNames.rider,
      ),
      child: Row(
        children: [
          Icon(
            admin
                ? AppIcons.storefront
                : support
                ? AppIcons.support
                : AppIcons.delivery,
            color: AppColors.primary,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  admin
                      ? l10n.adminDashboard
                      : support
                      ? l10n.supportDesk
                      : l10n.riderDashboard,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.onSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  admin
                      ? l10n.adminDashboardHint
                      : support
                      ? l10n.supportDeskHint
                      : l10n.riderDashboardHint,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const Icon(AppIcons.chevronForward, color: AppColors.primary),
        ],
      ),
    );
  }
}
