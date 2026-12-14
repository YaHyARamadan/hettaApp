import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

enum ProgressStepState { done, current, upcoming }

/// One line of the order's progress: a circle (a check when done, the
/// step's icon pulsing when it is the one in progress, faded when ahead),
/// the line down to the next step, and the step's words.
class ProgressStepRow extends StatelessWidget {
  const ProgressStepRow({
    super.key,
    required this.label,
    required this.icon,
    required this.state,
    this.isLast = false,
  });

  final String label;
  final IconData icon;
  final ProgressStepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final bool current = state == ProgressStepState.current;
    final bool done = state == ProgressStepState.done;
    final (Color fill, Color ink) = switch (state) {
      ProgressStepState.done => (AppColors.action, AppColors.onAction),
      ProgressStepState.current => (AppColors.primary, AppColors.onPrimary),
      ProgressStepState.upcoming => (
        AppColors.surfaceCream,
        AppColors.onSurface.withValues(alpha: 0.35),
      ),
    };
    final Widget circle = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: current
            ? Border.all(color: AppColors.onSurface, width: 2)
            : null,
      ),
      child: Icon(done ? AppIcons.check : icon, size: 18, color: ink),
    );
    return Semantics(
      label: label,
      selected: current,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                if (current)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.8, end: 1),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: circle,
                  )
                else
                  circle,
                if (!isLast)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 3,
                      constraints: const BoxConstraints(minHeight: 16),
                      color: done ? AppColors.onSurface : AppColors.line,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 8, bottom: isLast ? 0 : 16),
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.onSurface.withValues(
                      alpha: state == ProgressStepState.upcoming ? 0.5 : 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
