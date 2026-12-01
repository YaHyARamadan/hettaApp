import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

enum TimelineStepState { done, current, upcoming }

/// One circle and label of the tracking timeline. A finished step shows a
/// check, the current one its own [icon] on yellow, and an upcoming one a
/// faded check.
class TimelineStep extends StatelessWidget {
  const TimelineStep({
    super.key,
    required this.label,
    required this.icon,
    required this.state,
  });

  final String label;
  final IconData icon;
  final TimelineStepState state;

  @override
  Widget build(BuildContext context) {
    final bool isCurrent = state == TimelineStepState.current;
    final (Color background, Color foreground) = switch (state) {
      TimelineStepState.done => (AppColors.onSurface, AppColors.onSecondary),
      TimelineStepState.current => (AppColors.primary, AppColors.onSurface),
      TimelineStepState.upcoming => (
        AppColors.surfaceCream,
        AppColors.onSurface.withValues(alpha: 0.4),
      ),
    };
    return Semantics(
      label: label,
      selected: isCurrent,
      child: SizedBox(
        width: 88,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
                border: isCurrent
                    ? Border.all(color: AppColors.onSurface, width: 2)
                    : null,
              ),
              child: Icon(
                isCurrent ? icon : AppIcons.check,
                color: foreground,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
