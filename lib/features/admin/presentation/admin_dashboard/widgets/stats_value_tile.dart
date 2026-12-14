import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One number of the statistics; it counts up when it changes.
class StatsValueTile extends StatelessWidget {
  const StatsValueTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final num value;
  final String Function(num value) format;

  /// The company's profit stands out.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primarySoft : scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? AppColors.primary : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.ink700),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, shown, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                format(shown),
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  color: highlight ? AppColors.ink900 : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ],
      ),
    );
  }
}
