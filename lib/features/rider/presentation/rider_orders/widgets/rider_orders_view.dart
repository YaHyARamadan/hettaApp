import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/app_staff_header.dart';
import 'package:hetta/features/rider/presentation/rider_orders/widgets/rider_my_orders_list.dart';
import 'package:material_ui/material_ui.dart';

/// Active and History, as two pill tabs on the night road.
class RiderOrdersView extends StatelessWidget {
  const RiderOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.page,
        body: AppRoleBackground(
          child: Column(
            children: [
              AppStaffHeader(title: l10n.riderMyOrders),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.line),
                ),
                child: TabBar(
                  labelColor: AppColors.onPrimary,
                  unselectedLabelColor: AppColors.ink900,
                  labelStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: [
                    Tab(height: 40, text: l10n.riderActiveTab),
                    Tab(height: 40, text: l10n.riderHistoryTab),
                  ],
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    RiderMyOrdersList(history: false),
                    RiderMyOrdersList(history: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
