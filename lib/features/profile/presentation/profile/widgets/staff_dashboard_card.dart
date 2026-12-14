import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// For staff (admins, riders, customer service, stores): the way into their
/// dashboard.
class StaffDashboardCard extends StatelessWidget {
  const StaffDashboardCard({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (
      String route,
      IconData icon,
      String title,
      String hint,
    ) = switch (role) {
      UserRole.admin || UserRole.manager => (
        RouteNames.admin,
        AppIcons.shield,
        l10n.adminDashboard,
        l10n.adminDashboardHint,
      ),
      UserRole.support => (
        RouteNames.reports,
        AppIcons.support,
        l10n.supportDesk,
        l10n.supportDeskHint,
      ),
      UserRole.merchant => (
        RouteNames.storeDashboard,
        AppIcons.storefront,
        l10n.storeDashboard,
        l10n.storeDashboardHint,
      ),
      UserRole.rider || UserRole.customer => (
        RouteNames.rider,
        AppIcons.delivery,
        l10n.riderDashboard,
        l10n.riderDashboardHint,
      ),
    };
    return AppSurfaceCard(
      borderRadius: 16,
      color: AppColors.inkSolid,
      onTap: () => context.pushNamed(route),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.onSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  hint,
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
