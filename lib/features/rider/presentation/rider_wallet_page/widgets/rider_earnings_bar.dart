import 'dart:math' as math;

import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One bar of the earnings chart: grows to [fraction] of the chart's height,
/// yellow when it earned, a grey stub when it did not, dark when selected.
class RiderEarningsBar extends StatelessWidget {
  const RiderEarningsBar({
    super.key,
    required this.fraction,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  /// 0 to 1, against the period's best bar.
  final double fraction;
  final bool selected;

  /// What a screen reader says for the bar.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.of(context).disableAnimations;
    final Color color = selected
        ? AppColors.onSurface
        : fraction == 0
        ? AppColors.ink100
        : AppColors.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction),
            duration: Duration(milliseconds: still ? 0 : 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FractionallySizedBox(
              heightFactor: math.max(value, 0.03),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                    bottom: Radius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
