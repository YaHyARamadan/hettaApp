import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_shadows.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The white card of the app: a hairline border and one soft tinted
/// shadow that lifts a little on hover. Pass [onTap] to make the whole card tappable, and
/// [selected] to draw the dark selection border.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = AppRadii.card,
    this.selected = false,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    return AppPressable(
      enabled: onTap != null,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.onSurface : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: hovered ? AppShadows.lifted : AppShadows.card,
        ),
        child: Material(
          color: color ?? AppColors.surface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
      child: const SizedBox.shrink(),
    );
  }
}
