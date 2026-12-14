import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_bottom_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

/// One tab of the bottom bar: the icon sits in a pill that grows in when
/// the tab is selected, with the label under it.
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
      AnimatedContainer(
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
        width: selected ? 56 : 40,
        height: 30,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: AppRadii.pill,
        ),
        child: AnimatedScale(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          scale: selected ? 1.08 : 1,
          child: Icon(
            item.icon,
            size: 22,
            color: selected ? AppColors.onPrimary : AppColors.ink500,
          ),
        ),
      ),
      const SizedBox(height: 4),
      AnimatedDefaultTextStyle(
        duration: AppMotion.short,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.ink900 : AppColors.ink500,
        ),
        child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}
