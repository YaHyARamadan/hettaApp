import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_bottom_nav_bar.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The customer's tabs: Home, Categories, Orders and Account, one branch
/// each and in the same order.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<AppBottomNavItem> items = [
      AppBottomNavItem(icon: AppIcons.home, label: l10n.navHome),
      AppBottomNavItem(icon: AppIcons.categories, label: l10n.navCategories),
      AppBottomNavItem(icon: AppIcons.orders, label: l10n.navOrders),
      AppBottomNavItem(icon: AppIcons.profile, label: l10n.navProfile),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        items: items,
        selectedIndex: navigationShell.currentIndex,
        onTap: _onTap,
      ),
    );
  }
}
