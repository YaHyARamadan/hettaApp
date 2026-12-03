import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppStepButton extends StatelessWidget {
  const AppStepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: filled ? AppColors.primary : Colors.transparent,
      foregroundColor: AppColors.onSurface,
    ),
    icon: Icon(icon, size: 20),
  );
}
