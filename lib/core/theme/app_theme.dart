import 'package:hatta/core/theme/app_colors.dart';
import 'package:hatta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  /// Light theme only for now.
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    // Roles not listed here (containers, outline, ...) are derived from the
    // seed so they stay Material 3 compliant.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      error: AppColors.error,
      onError: AppColors.onError,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
    ),
    fontFamily: AppTextStyles.fontFamily,
  );
}
