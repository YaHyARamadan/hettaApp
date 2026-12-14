import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

/// A square tool on the rider's order card: a big icon over a short label,
/// easy to hit while on the road.
class RiderToolButton extends StatelessWidget {
  const RiderToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AppPressable(
        builder: (context, hovered, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 96,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: hovered ? AppColors.primary : AppColors.riderTile,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.onSurface, width: 1.5),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.onSurface, size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
        child: const SizedBox.shrink(),
      ),
    ),
  );
}
