import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A flat round badge holding an icon or a short text: the "%" of an
/// offer, a gift, a bell.
class AppGlossyBadge extends StatelessWidget {
  const AppGlossyBadge({
    super.key,
    required this.color,
    this.icon,
    this.label,
    this.size = 64,
    this.foreground = AppColors.onSecondary,
  }) : assert(icon != null || label != null);

  final Color color;
  final IconData? icon;
  final String? label;
  final double size;
  final Color foreground;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.7),
          width: size * 0.04,
        ),
      ),
      child: Center(
        child: icon != null
            ? Icon(icon, color: foreground, size: size * 0.46)
            : Text(
                label!,
                style: TextStyle(
                  color: foreground,
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
      ),
    ),
  );
}
