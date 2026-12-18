import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/about_hetta_dialog.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/appearance_sheet.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/delete_account_row.dart';
import 'package:hetta/features/support/presentation/support/support_sheet.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/language_sheet.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/log_out_dialog.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_menu_row.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// The account shortcuts for [role], ending with "Log out". Customers (and
/// the main admin, who has everything) get the shopping ones; riders,
/// customer service, managers and stores only what their work needs.
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key, required this.role, required this.onLogOut});

  final UserRole role;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool shops = role == UserRole.customer || role == UserRole.admin;
    final bool support = role == UserRole.support;
    return AppSurfaceCard(
      borderRadius: 16,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (shops) ...[
            ProfileMenuRow(
              icon: AppIcons.location,
              label: l10n.profileMyAddresses,
              onTap: () => context.pushNamed(RouteNames.addresses),
            ),
            ProfileMenuRow(
              icon: AppIcons.card,
              label: l10n.profilePaymentMethods,
              onTap: () => context.pushNamed(RouteNames.payment),
            ),
            ProfileMenuRow(
              icon: AppIcons.favorite,
              label: l10n.profileFavorites,
              onTap: () => context.pushNamed(RouteNames.favorites),
            ),
            ProfileMenuRow(
              icon: AppIcons.offer,
              label: l10n.profileOffers,
              onTap: () => context.pushNamed(RouteNames.offers),
            ),
          ],
          if (!support)
            ProfileMenuRow(
              icon: Icons.report_gmailerrorred_rounded,
              label: l10n.reportsMine,
              onTap: () => context.pushNamed(RouteNames.reports),
            ),
          if (shops)
            ProfileMenuRow(
              icon: Icons.shopping_bag_outlined,
              label: l10n.requestsMine,
              onTap: () => context.pushNamed(RouteNames.myRequests),
            ),
          if (role == UserRole.customer)
            ProfileMenuRow(
              icon: AppIcons.partner,
              label: l10n.profilePartner,
              onTap: () => context.pushNamed(RouteNames.partner),
            ),
          if (!support)
            ProfileMenuRow(
              icon: AppIcons.support,
              label: l10n.profileHelp,
              onTap: () => SupportSheet.show(context),
            ),
          ProfileMenuRow(
            icon: AppIcons.language,
            label: l10n.profileLanguage,
            onTap: () => LanguageSheet.show(context),
          ),
          ProfileMenuRow(
            icon: Icons.dark_mode_outlined,
            label: AppLocalizations.of(context).profileAppearance,
            onTap: () => AppearanceSheet.show(context),
          ),
          ProfileMenuRow(
            icon: Icons.info_outline_rounded,
            label: l10n.profileAbout,
            onTap: () => AboutHettaDialog.show(context),
          ),
          // The main admin's account cannot be deleted from the app.
          if (role != UserRole.admin) DeleteAccountRow(onDeleted: onLogOut),
          ProfileMenuRow(
            icon: Icons.logout_rounded,
            label: l10n.profileLogOut,
            danger: true,
            showDivider: false,
            onTap: () async {
              if (await LogOutDialog.confirm(context)) onLogOut();
            },
          ),
        ],
      ),
    );
  }
}
