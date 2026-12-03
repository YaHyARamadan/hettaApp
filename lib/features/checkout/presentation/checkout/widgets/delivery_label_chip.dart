import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class DeliveryLabelChip extends StatelessWidget {
  const DeliveryLabelChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: const ShapeDecoration(
      color: AppColors.primary,
      shape: StadiumBorder(),
    ),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
    ),
  );
}
