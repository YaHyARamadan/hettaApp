import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_activity_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_offers_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_orders_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_products_tab.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_team_tab.dart';
import 'package:material_ui/material_ui.dart';

/// The admin's four tabs under one header.
class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppGradientBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppBackHeader(title: l10n.adminDashboard),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.center,
                  labelColor: AppColors.onSurface,
                  unselectedLabelColor: AppColors.onSurface.withValues(
                    alpha: 0.6,
                  ),
                  labelStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  indicatorColor: AppColors.accent,
                  tabs: [
                    Tab(text: l10n.adminTabOrders),
                    Tab(text: l10n.adminTabProducts),
                    Tab(text: l10n.adminTabOffers),
                    Tab(text: l10n.adminTabTeam),
                    Tab(text: l10n.adminTabActivity),
                  ],
                ),
                const Expanded(
                  child: TabBarView(
                    children: [
                      AdminOrdersTab(),
                      AdminProductsTab(),
                      AdminOffersTab(),
                      AdminTeamTab(),
                      AdminActivityTab(),
                    ],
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
