import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One amenity: its icon and name on a grey pill.
class StoreAmenityChip extends StatelessWidget {
  const StoreAmenityChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: AppColors.surfaceCream,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.onSurface),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    ),
  );
}
