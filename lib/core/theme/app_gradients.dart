import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppGradients {
  static final LinearGradient primaryVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primary, AppColors.primarySoft, AppColors.surfaceCream],
    stops: const [0, 0.55, 1],
  );
}
