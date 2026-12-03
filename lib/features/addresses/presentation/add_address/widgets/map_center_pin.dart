import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The pin at the middle of the map. Its tip sits on the map's center, so it
/// is lifted by half its height.
class MapCenterPin extends StatelessWidget {
  const MapCenterPin({super.key});

  static const double _size = 52;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, -_size / 2),
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Icon(
        AppIcons.location,
        size: _size,
        color: AppColors.onSurface,
      ),
    ),
  );
}
