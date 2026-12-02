import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:material_ui/material_ui.dart';

/// A cream confirmation dialog with Cancel and a confirm button, for actions
/// that are hard to undo. Set [destructive] for the red confirm button.
abstract final class AppConfirmDialog {
  /// Shows the dialog and returns true when the user confirmed it.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    IconData? icon,
    bool destructive = false,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surfaceCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: icon == null
            ? null
            : AppIconCircle(
                icon: icon,
                size: 64,
                backgroundColor: destructive
                    ? AppColors.error
                    : AppColors.primary,
                iconColor: destructive
                    ? AppColors.onError
                    : AppColors.onSurface,
              ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: AppColors.onSurface.withValues(alpha: 0.8),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowButtonSpacing: 8,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              minimumSize: const Size(112, 48),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppColors.onSurface, width: 1.5),
            ),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: destructive
                  ? AppColors.error
                  : AppColors.primary,
              foregroundColor: destructive
                  ? AppColors.onError
                  : AppColors.onSurface,
              minimumSize: const Size(112, 48),
              shape: const StadiumBorder(),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
