import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppGradients {
  /// A getter so it follows the light or dark look in force.
  static LinearGradient get primaryVertical => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.isDark ? AppColors.primarySoft : const Color(0xFFFFF6DA),
      AppColors.page,
    ],
    stops: const [0, 0.45],
  );
}
