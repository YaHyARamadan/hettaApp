import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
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
  Widget build(BuildContext context) => Material(
    // Fill the rounded corners too, so the transparent page underneath cannot
    // show through as black artifacts on the navigation bar edges.
    color: AppColors.surfaceCream,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (int index = 0; index < items.length; index++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selectedIndex == index,
                  label: items[index].label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onTap(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: selectedIndex == index
                          ? Container(
                              constraints: const BoxConstraints(minHeight: 50),
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: _NavItemContent(
                                item: items[index],
                                selected: true,
                              ),
                            )
                          : _NavItemContent(
                              item: items[index],
                              selected: false,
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

class _NavItemContent extends StatelessWidget {
  const _NavItemContent({required this.item, required this.selected});

  final AppBottomNavItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(item.icon, size: 22, color: AppColors.onPrimary),
      const SizedBox(height: 2),
      Text(
        item.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.caption.copyWith(
          fontSize: 10,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          color: AppColors.onPrimary,
        ),
      ),
    ],
  );
}
