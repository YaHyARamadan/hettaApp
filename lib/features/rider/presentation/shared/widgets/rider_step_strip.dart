import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:material_ui/material_ui.dart';

/// The five steps of a delivery as a row of dots: done steps filled, the
/// current one ringed, the rest faded. The current step is named under it.
class RiderStepStrip extends StatelessWidget {
  const RiderStepStrip({super.key, required this.step});

  final RiderStep step;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.riderSteps}: ${step.done(l10n)}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Row(
              children: [
                for (final RiderStep s in RiderStep.values) ...[
                  if (s.index > 0)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        height: 3,
                        color: s.index <= step.index
                            ? AppColors.action
                            : AppColors.line,
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutBack,
                    width: s == step ? 34 : 28,
                    height: s == step ? 34 : 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: s.index < step.index
                          ? AppColors.action
                          : s == step
                          ? AppColors.primary
                          : AppColors.surfaceCream,
                      border: s == step
                          ? Border.all(color: AppColors.onSurface, width: 2)
                          : null,
                    ),
                    child: Icon(
                      s.icon,
                      size: 16,
                      color: s.index < step.index
                          ? AppColors.onAction
                          : s == step
                          ? AppColors.onPrimary
                          : AppColors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              step.done(l10n),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
