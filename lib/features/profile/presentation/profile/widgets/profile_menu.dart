import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/about_hetta_dialog.dart';
import 'package:hetta/features/support/support.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/log_out_dialog.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_menu_row.dart';
import 'package:material_ui/material_ui.dart';

/// The account shortcuts, ending with "Log out".
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key, required this.onLogOut});

  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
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
          ProfileMenuRow(
            icon: AppIcons.notification,
            label: l10n.profileNotifications,
            onTap: () => context.pushNamed(RouteNames.notifications),
          ),
          ProfileMenuRow(
            icon: Icons.report_gmailerrorred_rounded,
            label: l10n.reportsMine,
            onTap: () => context.pushNamed(RouteNames.reports),
          ),
          ProfileMenuRow(
            icon: Icons.shopping_bag_outlined,
            label: l10n.requestsMine,
            onTap: () => context.pushNamed(RouteNames.myRequests),
          ),
          ProfileMenuRow(
            icon: AppIcons.support,
            label: l10n.profileHelp,
            onTap: () => SupportSheet.show(context),
          ),
          ProfileMenuRow(
            icon: Icons.info_outline_rounded,
            label: l10n.profileAbout,
            onTap: () => AboutHettaDialog.show(context),
          ),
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
