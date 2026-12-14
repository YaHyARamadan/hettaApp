import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One key number on the admin's navy band. Numbers count up when they
/// change.
class AdminKpiTile extends StatelessWidget {
  const AdminKpiTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.format,
  });

  final IconData icon;
  final String label;
  final int value;

  /// Writes the number (money, for example); plain digits by default.
  final String Function(int value)? format;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, shown, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                format?.call(shown.round()) ?? '${shown.round()}',
                maxLines: 1,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    ),
  );
}
