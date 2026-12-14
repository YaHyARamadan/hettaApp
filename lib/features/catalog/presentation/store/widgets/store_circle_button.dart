import 'package:hetta/core/theme/app_shadows.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A round button on the cover picture, on its own solid backdrop so it
/// reads on any photo.
class StoreCircleButton extends StatelessWidget {
  const StoreCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.line),
      boxShadow: AppShadows.card,
    ),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22, color: AppColors.onSurface),
    ),
  );
}
