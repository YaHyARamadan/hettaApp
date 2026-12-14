import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The look of a toast: neutral, a success tick or an error cross.
enum AppSnackBarType { info, success, error }

/// Toasts in the design's style: a rounded floating bar with a round icon and
/// the message. Showing one replaces the current one. Pass [actionLabel] and
/// [onAction] for an action such as "Undo".
abstract final class AppSnackBar {
  static void info(BuildContext context, String message) =>
      show(context, message);

  static void success(BuildContext context, String message) =>
      show(context, message, type: AppSnackBarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: AppSnackBarType.error);

  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final (Color tint, IconData icon, Color iconBackground) = switch (type) {
      AppSnackBarType.info => (
        AppColors.primarySoft,
        AppIcons.check,
        AppColors.action,
      ),
      AppSnackBarType.success => (
        Color.alphaBlend(
          AppColors.success.withValues(alpha: 0.2),
          AppColors.surfaceCream,
        ),
        AppIcons.check,
        AppColors.success,
      ),
      AppSnackBarType.error => (
        Color.alphaBlend(
          AppColors.error.withValues(alpha: 0.18),
          AppColors.surfaceCream,
        ),
        AppIcons.close,
        AppColors.error,
      ),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: tint,
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: AppColors.onSurface,
                  onPressed: onAction ?? () {},
                ),
          content: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: type == AppSnackBarType.info
                      ? AppColors.onAction
                      : AppColors.onSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
