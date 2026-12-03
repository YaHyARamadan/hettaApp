import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class AppSummaryRow extends StatelessWidget {
  const AppSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle style =
        (emphasized ? AppTextStyles.title : AppTextStyles.body).copyWith(
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
          color: AppColors.onSurface.withValues(alpha: emphasized ? 1 : 0.8),
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
