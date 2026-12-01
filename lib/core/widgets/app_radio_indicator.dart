import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A read-only radio circle that shows whether its row is selected. The row
/// itself handles the tap.
class AppRadioIndicator extends StatelessWidget {
  const AppRadioIndicator({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOutCubic,
    width: 24,
    height: 24,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected
            ? AppColors.onSurface
            : AppColors.onSurface.withValues(alpha: 0.4),
        width: 2,
      ),
    ),
    child: AnimatedScale(
      scale: selected ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primaryDeep,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}
