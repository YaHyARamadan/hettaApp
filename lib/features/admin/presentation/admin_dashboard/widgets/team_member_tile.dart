import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/role_label.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// A team member with their role and a menu to change or remove it. The
/// super admin has no menu: nobody changes them from the app.
class TeamMemberTile extends StatelessWidget {
  const TeamMemberTile({super.key, required this.member, required this.onRole});

  final TeamMember member;
  final ValueChanged<UserRole> onRole;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 4, 10),
      child: Row(
        children: [
          Icon(switch (member.role) {
            UserRole.admin || UserRole.manager => AppIcons.shield,
            UserRole.support => AppIcons.support,
            _ => AppIcons.delivery,
          }, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name.isEmpty ? member.email : member.name,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${member.isSuperAdmin ? l10n.adminSuperAdmin : roleLabel(l10n, member.role)}'
                  ' · ${member.email}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
                if (member.role == UserRole.rider)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${l10n.adminRiderStats(member.activeOrders, member.deliveredToday)}\n'
                      '${l10n.adminRiderTotals(member.deliveredTotal, Formatters.formatPiasters(member.extraFeesInPiasters, Localizations.localeOf(context).languageCode))}',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: member.activeOrders > 0
                            ? AppColors.accent
                            : AppColors.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (member.phone.isNotEmpty)
            IconButton(
              tooltip: l10n.adminCallMember,
              onPressed: () => ExternalLinks.call(member.phone),
              icon: const Icon(AppIcons.call),
            ),
          if (member.isSuperAdmin)
            Tooltip(
              message: l10n.adminSuperAdminProtected,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(AppIcons.lock),
              ),
            )
          else
            PopupMenuButton<UserRole>(
              onSelected: onRole,
              itemBuilder: (context) => [
                for (final UserRole role in UserRole.values)
                  // Store accounts are opened from the store, not given here.
                  if (role != member.role && role != UserRole.merchant)
                    PopupMenuItem(
                      value: role,
                      child: Text(switch (role) {
                        UserRole.admin => l10n.adminMakeAdmin,
                        UserRole.manager => l10n.adminMakeManager,
                        UserRole.rider => l10n.adminMakeRider,
                        UserRole.support => l10n.adminMakeSupport,
                        UserRole.merchant => l10n.roleMerchant,
                        UserRole.customer => l10n.adminRemoveFromTeam,
                      }),
                    ),
              ],
            ),
        ],
      ),
    );
  }
}
