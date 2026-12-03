import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_orders_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_team_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_orders_tab.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_profile_tab.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_team_tab.dart';
import 'package:material_ui/material_ui.dart';

/// The store's tabs: orders, products, offers, codes (owner), team (owner)
/// and the store profile (owner).
class StoreDashboardView extends StatelessWidget {
  const StoreDashboardView({super.key, required this.store});

  final MyStore store;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool owner = store.isOwner;
    final List<(String, Widget)> tabs = [
      (l10n.adminTabOrders, const StoreOrdersTab()),
      (l10n.adminTabProducts, const AdminProductsTab()),
      (l10n.adminTabOffers, const AdminOffersTab()),
      if (owner) (l10n.adminTabPromos, const PromosTab()),
      if (owner) (l10n.adminTabTeam, const StoreTeamTab()),
      if (owner) (l10n.storeProfile, StoreProfileTab(storeId: store.id)),
    ];
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<StoreOrdersCubit>(param1: store.id)..load(),
        ),
        BlocProvider(
          create: (_) => getIt<AdminProductsCubit>(param1: store.id)..load(),
        ),
        BlocProvider(
          create: (_) => getIt<AdminOffersCubit>(param1: store.id)..load(),
        ),
        BlocProvider(
          create: (_) => getIt<PromosCubit>(param1: store.id)..load(),
        ),
        BlocProvider(
          create: (_) => getIt<StoreTeamCubit>(param1: store.id)..load(),
        ),
      ],
      child: DefaultTabController(
        length: tabs.length,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AppGradientBackground(
            child: Column(
              children: [
                AppBackHeader(
                  title: store.name(
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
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
                  tabs: [for (final (title, _) in tabs) Tab(text: title)],
                ),
                Expanded(
                  child: TabBarView(
                    children: [for (final (_, tab) in tabs) tab],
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
