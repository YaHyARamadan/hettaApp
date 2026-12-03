import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_orders_list.dart';
import 'package:hetta/features/requests/requests.dart';
import 'package:material_ui/material_ui.dart';

/// Two tabs: open orders to take, and the rider's own deliveries.
class RiderHomeView extends StatelessWidget {
  const RiderHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppGradientBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppBackHeader(title: l10n.riderDashboard),
                TabBar(
                  labelColor: AppColors.onSurface,
                  unselectedLabelColor: AppColors.onSurface.withValues(
                    alpha: 0.6,
                  ),
                  labelStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  indicatorColor: AppColors.accent,
                  tabs: [
                    Tab(text: l10n.riderTabAvailable),
                    Tab(text: l10n.riderTabMine),
                    Tab(text: l10n.riderTabRequests),
                  ],
                ),
                const Expanded(
                  child: TabBarView(
                    children: [
                      RiderOrdersList(mine: false),
                      RiderOrdersList(mine: true),
                      OpenRequestsList(),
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
