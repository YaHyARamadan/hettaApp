import 'package:hetta/core/widgets/app_bottom_nav_bar.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class AppNavItemContent extends StatelessWidget {
  const AppNavItemContent({
    super.key,
    required this.item,
    required this.selected,
  });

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
