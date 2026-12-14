import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/widgets/app_bottom_nav_bar.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's app: Home (online switch, today, orders to take), Orders
/// (active and history), Wallet and Profile, under one bottom bar. One orders
/// ViewModel serves every tab, so the board is read once every refresh.
class RiderShell extends StatelessWidget {
  const RiderShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<RiderOrdersCubit>()..load()),
        BlocProvider(create: (_) => getIt<RiderOnlineCubit>()..load()),
      ],
      child: AppRoleScope(
        look: AppRoleLook.rider,
        child: Scaffold(
          backgroundColor: AppColors.page,
          body: navigationShell,
          bottomNavigationBar: AppBottomNavBar(
            items: [
              AppBottomNavItem(icon: AppIcons.home, label: l10n.navHome),
              AppBottomNavItem(icon: AppIcons.orders, label: l10n.navOrders),
              AppBottomNavItem(icon: AppIcons.wallet, label: l10n.riderWallet),
              AppBottomNavItem(icon: AppIcons.profile, label: l10n.navProfile),
            ],
            selectedIndex: navigationShell.currentIndex,
            onTap: _onTap,
          ),
        ),
      ),
    );
  }
}
