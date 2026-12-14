import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_looping_paint.dart';
import 'package:hetta/core/widgets/motion/aurora_motion_painter.dart';
import 'package:material_ui/material_ui.dart';

/// The moving background of the side the page belongs to: the yellow water
/// for customers, a plain light page for riders, and for the admin and customer
/// service a navy band with aurora light over a cool grey page.
class AppRoleBackground extends StatelessWidget {
  const AppRoleBackground({super.key, required this.child});

  final Widget child;

  /// Height of the admin's navy band behind the header and key numbers.
  static const double bandHeight = 230;

  @override
  Widget build(BuildContext context) {
    final AppRoleStyle style = AppRoleStyle.of(context);
    return switch (style.look) {
      AppRoleLook.customer => AppGradientBackground(child: child),
      AppRoleLook.rider => AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            (AppColors.isDark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
        child: ColoredBox(
          color: AppColors.page,
          child: SafeArea(bottom: false, child: child),
        ),
      ),
      AppRoleLook.admin ||
      AppRoleLook.support => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: ColoredBox(
          color: AppColors.adminSurface,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: bandHeight + MediaQuery.paddingOf(context).top,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.adminInk,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(32),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(32),
                    ),
                    child: AppLoopingPaint(
                      period: const Duration(seconds: 16),
                      painter: (loop) =>
                          AuroraMotionPainter(loop, tint: style.accent),
                    ),
                  ),
                ),
              ),
              SafeArea(bottom: false, child: child),
            ],
          ),
        ),
      ),
    };
  }
}
