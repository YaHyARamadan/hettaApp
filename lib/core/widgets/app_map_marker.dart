import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A round pin with an icon, for points on a map.
class AppMapMarker extends StatelessWidget {
  const AppMapMarker({
    super.key,
    required this.icon,
    this.color = AppColors.onSurface,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.onSecondary, width: 3),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Icon(icon, size: 20, color: AppColors.onSecondary),
    ),
  );
}
