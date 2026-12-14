import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_shadows.dart';
import 'package:hetta/core/widgets/app_nav_item_content.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.line)),
      boxShadow: AppShadows.lifted,
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Row(
          children: [
            for (int index = 0; index < items.length; index++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selectedIndex == index,
                  label: items[index].label,
                  child: AppPressable(
                    child: InkWell(
                      borderRadius: AppRadii.cardAll,
                      onTap: () {
                        if (selectedIndex != index) {
                          HapticFeedback.selectionClick();
                        }
                        onTap(index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: AppNavItemContent(
                          item: items[index],
                          selected: selectedIndex == index,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
