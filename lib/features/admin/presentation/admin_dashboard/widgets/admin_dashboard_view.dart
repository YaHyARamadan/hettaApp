import 'package:go_router/go_router.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/admin_accounts_tab.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/admin_couriers_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_activity_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_finance_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_kpi_strip.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_offers_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_orders_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_places_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_products_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_section_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_team_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/promos_tab.dart';
import 'package:material_ui/material_ui.dart';

/// The admin's control room: today's numbers on a navy band, a pill bar of
/// sections, and the section's page on a cool grey surface. A company
/// manager gets the shop's sections without the team and the activity log.
class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The team and the activity log are the main admin's (the database
    // refuses them to managers as well).
    final bool owner = AppServices.session.role != 'manager';
    final List<(IconData, String, Widget)> sections = [
      (AppIcons.receipt, l10n.adminTabOrders, const AdminOrdersTab()),
      (AppIcons.wallet, l10n.adminTabFinance, const AdminFinanceTab()),
      (AppIcons.bag, l10n.adminTabProducts, const AdminProductsTab()),
      (AppIcons.offer, l10n.adminTabOffers, const AdminOffersTab()),
      (AppIcons.storefront, l10n.adminTabPlaces, const AdminPlacesTab()),
      (AppIcons.promo, l10n.adminTabPromos, const PromosTab()),
      if (owner)
        (AppIcons.lock, l10n.adminTabAccounts, const AdminAccountsTab()),
      // Approving a partner makes the account a rider: a role change, so
      // the main admin's, like the accounts (migration 0030).
      if (owner)
        (AppIcons.partner, l10n.adminTabCouriers, const AdminCouriersTab()),
      if (owner) (AppIcons.person, l10n.adminTabTeam, const AdminTeamTab()),
      if (owner)
        (AppIcons.history, l10n.adminTabActivity, const AdminActivityTab()),
    ];
    return DefaultTabController(
      length: sections.length,
      child: Scaffold(
        backgroundColor: AppColors.adminSurface,
        body: AppRoleBackground(
          // The title and today's numbers scroll away with the page, so the
          // section's list gets the whole screen; the section bar stays.
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: AppBackHeader(
                  title: l10n.adminDashboard,
                  trailing: IconButton(
                    tooltip: l10n.supportDesk,
                    onPressed: () => context.pushNamed(RouteNames.reports),
                    icon: const Icon(
                      Icons.report_gmailerrorred_rounded,
                      color: AppColors.onSecondary,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: AdminKpiStrip()),
            ],
            body: Column(
              children: [
                ColoredBox(
                  color: AppColors.adminInk,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelStyle: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      tabs: [
                        for (final (icon, label, _) in sections)
                          AdminSectionTab(icon: icon, label: label),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [for (final (_, _, page) in sections) page],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
