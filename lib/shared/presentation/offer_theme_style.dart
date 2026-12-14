import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// The colors of an offer banner in each [OfferTheme]: its background
/// gradient, its text, and its button. Shared so the offers page and the
/// editor's preview look the same.
final class OfferThemeStyle {
  const OfferThemeStyle._({
    required this.gradient,
    required this.foreground,
    required this.buttonBackground,
    required this.buttonForeground,
  });

  final Gradient gradient;
  final Color foreground;
  final Color buttonBackground;
  final Color buttonForeground;

  /// A swatch for the style picker.
  Color get swatch => gradient.colors.first;

  factory OfferThemeStyle.of(OfferTheme theme) => switch (theme) {
    OfferTheme.yellow => OfferThemeStyle._(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryDeep],
      ),
      foreground: AppColors.onPrimary,
      buttonBackground: AppColors.inkSolid,
      buttonForeground: AppColors.onSecondary,
    ),
    OfferTheme.cream => OfferThemeStyle._(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.surfaceCream, AppColors.primarySoft],
      ),
      foreground: AppColors.onSurface,
      buttonBackground: AppColors.action,
      buttonForeground: AppColors.onAction,
    ),
    OfferTheme.dark => OfferThemeStyle._(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.offerDarkLight, AppColors.inkSolid],
      ),
      foreground: AppColors.onSecondary,
      buttonBackground: AppColors.primary,
      buttonForeground: AppColors.onPrimary,
    ),
    OfferTheme.red => OfferThemeStyle._(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.offerRed, AppColors.accent],
      ),
      foreground: AppColors.onSecondary,
      buttonBackground: AppColors.onSecondary,
      buttonForeground: AppColors.inkSolid,
    ),
    OfferTheme.green => OfferThemeStyle._(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.offerGreenLight, AppColors.offerGreen],
      ),
      foreground: AppColors.onSecondary,
      buttonBackground: AppColors.onSecondary,
      buttonForeground: AppColors.inkSolid,
    ),
  };
}
