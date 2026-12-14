import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One sum on the rider's order: a label, the amount and a note under it.
/// [highlight] tints it green, for what the rider earns.
class RiderMoneyBox extends StatelessWidget {
  const RiderMoneyBox({
    super.key,
    required this.label,
    required this.value,
    required this.note,
    required this.style,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String note;
  final TextStyle style;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final Color fill = highlight
        ? AppColors.tintFill(AppColors.success, alpha: 0.08)
        : AppColors.ink100;
    final TextStyle small = AppTextStyles.caption.copyWith(
      color: AppColors.ink700,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: small),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: highlight
                  ? style.copyWith(
                      color: AppColors.readableOn(fill, AppColors.success),
                    )
                  : style,
            ),
          ),
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
        ],
      ),
    );
  }
}
