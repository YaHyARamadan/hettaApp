import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppStepButton extends StatelessWidget {
  const AppStepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.onPressed,
    this.compact = false,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback? onPressed;

  /// A 36 point button, for lists such as the cart.
  final bool compact;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: filled ? AppColors.primary : Colors.transparent,
      // Dark ink on the yellow fill, in both looks.
      foregroundColor: filled ? AppColors.onPrimary : AppColors.onSurface,
      fixedSize: compact ? const Size.square(36) : null,
      minimumSize: compact ? const Size.square(36) : null,
      padding: compact ? EdgeInsets.zero : null,
      tapTargetSize: compact ? MaterialTapTargetSize.shrinkWrap : null,
    ),
    icon: Icon(icon, size: compact ? 18 : 20),
  );
}
