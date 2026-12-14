import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_page_transitions.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  /// The theme of the look in force ([AppColors.apply] picks light or dark
  /// before the app builds).
  static ThemeData get current => _build();

  /// Kept for tests and the startup error page: the look in force.
  static ThemeData get light => _build();

  static ThemeData _build() => ThemeData(
    useMaterial3: true,
    brightness: AppColors.isDark ? Brightness.dark : Brightness.light,
    // Roles not listed here (containers, outline, ...) keep the ColorScheme
    // defaults until the palette defines them.
    colorScheme: ColorScheme(
      brightness: AppColors.isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      error: AppColors.error,
      onError: AppColors.onError,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.ink300,
      outlineVariant: AppColors.line,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceCream,
      surfaceContainerHigh: AppColors.surfaceCream,
      surfaceContainerHighest: AppColors.ink100,
      onSurfaceVariant: AppColors.ink500,
    ),
    fontFamily: AppTextStyles.fontFamily,
    scaffoldBackgroundColor: AppColors.page,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardAll,
        side: BorderSide(color: AppColors.line),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.page,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink900,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: AppTextStyles.title.copyWith(color: AppColors.ink900),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.ink300,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.sheet)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        minimumSize: const Size(64, 48),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.cardAll),
        textStyle: AppTextStyles.title,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceCream,
      selectedColor: AppColors.primary,
      secondarySelectedColor: AppColors.primary,
      checkmarkColor: AppColors.onPrimary,
      secondaryLabelStyle: AppTextStyles.caption.copyWith(
        color: AppColors.onPrimary,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
      labelStyle: AppTextStyles.caption.copyWith(color: AppColors.ink900),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.ink900,
      linearTrackColor: AppColors.ink100,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: AppSharedAxisTransitionsBuilder(),
        // iOS keeps its native swipe-back gesture.
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: AppSharedAxisTransitionsBuilder(),
        TargetPlatform.macOS: AppSharedAxisTransitionsBuilder(),
        TargetPlatform.linux: AppSharedAxisTransitionsBuilder(),
      },
    ),
    // Text buttons stay ink: yellow text on white would be unreadable.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.onSurface,
        textStyle: AppTextStyles.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.onSurface,
        side: BorderSide(color: AppColors.onSurface),
        textStyle: AppTextStyles.button,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.onSurface,
      contentTextStyle: AppTextStyles.body.copyWith(
        color: AppColors.onSecondary,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadii.cardAll),
      actionTextColor: AppColors.primary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: BorderSide(color: AppColors.line),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: BorderSide(color: AppColors.ink900, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadii.cardAll,
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      prefixIconColor: AppColors.ink500,
      suffixIconColor: AppColors.ink500,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.ink500),
      labelStyle: AppTextStyles.body.copyWith(color: AppColors.ink500),
      errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
    ),
  );
}
