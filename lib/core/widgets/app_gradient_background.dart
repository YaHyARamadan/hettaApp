import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The customer page: one flat, calm surface in the light or the dark look,
/// with the status bar icons set to match. Every customer screen sits on it,
/// so the app reads as one brand: white cards on a quiet page, black for
/// actions and the Hetta yellow for where you are.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({
    super.key,
    required this.child,
    this.skyline = false,
  });

  final Widget child;

  /// Kept for callers; the skyline is no longer drawn behind pages.
  final bool skyline;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppColors.isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: ColoredBox(
        color: AppColors.page,
        child: SafeArea(bottom: false, child: child),
      ),
    );
  }
}
