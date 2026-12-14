import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// An icon centered in a filled circle. Defaults to the brand yellow, the
/// style used for list leading icons and small action buttons.
class AppIconCircle extends StatelessWidget {
  const AppIconCircle({
    super.key,
    required this.icon,
    this.size = 48,
    this.iconSize,
    this.backgroundColor = AppColors.primary,
    this.iconColor,
  });

  final IconData icon;
  final double size;
  final double? iconSize;
  final Color backgroundColor;

  /// Dark ink by default, made lighter when [backgroundColor] is dark (a
  /// tint at night), so the icon always shows.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Icon(
      icon,
      size: iconSize ?? size * 0.5,
      color:
          iconColor ??
          AppColors.readableOn(backgroundColor, AppColors.onPrimary),
    ),
  );
}
