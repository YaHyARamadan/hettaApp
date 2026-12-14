import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Which side of the app a page belongs to. Each has its own look so a
/// rider, an admin and a customer never mistake one another's screens.
enum AppRoleLook { customer, rider, admin, support }

/// The colors of one side of the app, read with [AppRoleStyle.of]. Pages
/// get it from an `AppRoleScope` above them; customer pages have none and
/// read [AppRoleStyle.customer].
@immutable
final class AppRoleStyle extends ThemeExtension<AppRoleStyle> {
  const AppRoleStyle({
    required this.look,
    required this.headerForeground,
    required this.contentForeground,
    required this.accent,
    required this.onAccent,
    required this.tabSelected,
    required this.tabUnselected,
    required this.tabIndicator,
  });

  final AppRoleLook look;

  /// Titles and icons drawn straight on the page background.
  final Color headerForeground;

  /// Text drawn on the page below the header (empty and error messages).
  final Color contentForeground;

  /// The role's highlight (selected pills, key numbers).
  final Color accent;
  final Color onAccent;
  final Color tabSelected;
  final Color tabUnselected;
  final Color tabIndicator;

  /// Yellow and black on the brand gradient.
  /// A getter, not a field: it follows the light or dark look in force.
  static AppRoleStyle get customer => AppRoleStyle(
    look: AppRoleLook.customer,
    contentForeground: AppColors.onSurface,
    headerForeground: AppColors.onSurface,
    accent: AppColors.onSurface,
    onAccent: AppColors.primary,
    tabSelected: AppColors.onSurface,
    tabUnselected: Color(0x99111111),
    tabIndicator: AppColors.accent,
  );

  /// Light and clean, like the shop: white cards on a soft page, yellow
  /// for the actions only. Easy to read in the sun on the road.
  static AppRoleStyle get rider => AppRoleStyle(
    look: AppRoleLook.rider,
    contentForeground: AppColors.onSurface,
    headerForeground: AppColors.onSurface,
    accent: AppColors.primaryInk,
    onAccent: AppColors.onPrimary,
    tabSelected: AppColors.onPrimary,
    tabUnselected: AppColors.ink700,
    tabIndicator: AppColors.primary,
  );

  /// Navy on cool grey: quiet and dense, for running the shop.
  static const AppRoleStyle admin = AppRoleStyle(
    look: AppRoleLook.admin,
    contentForeground: AppColors.adminInk,
    headerForeground: AppColors.onSecondary,
    accent: AppColors.adminAccent,
    onAccent: AppColors.onSecondary,
    tabSelected: AppColors.adminInk,
    tabUnselected: Color(0xB3FFFFFF),
    tabIndicator: AppColors.onSecondary,
  );

  static const AppRoleStyle support = AppRoleStyle(
    look: AppRoleLook.support,
    contentForeground: AppColors.adminInk,
    headerForeground: AppColors.onSecondary,
    accent: AppColors.supportAccent,
    onAccent: AppColors.onSecondary,
    tabSelected: AppColors.adminInk,
    tabUnselected: Color(0xB3FFFFFF),
    tabIndicator: AppColors.onSecondary,
  );

  static AppRoleStyle forLook(AppRoleLook look) => switch (look) {
    AppRoleLook.customer => customer,
    AppRoleLook.rider => rider,
    AppRoleLook.admin => admin,
    AppRoleLook.support => support,
  };

  static AppRoleStyle of(BuildContext context) =>
      Theme.of(context).extension<AppRoleStyle>() ?? customer;

  @override
  AppRoleStyle copyWith({AppRoleLook? look}) =>
      look == null ? this : forLook(look);

  @override
  AppRoleStyle lerp(AppRoleStyle? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
