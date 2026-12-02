import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Asks to confirm logging out, since it ends the session.
abstract final class LogOutDialog {
  /// Shows the dialog and returns true when the user confirmed.
  static Future<bool> confirm(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surfaceCream,
        title: Text(l10n.profileLogOutConfirmTitle),
        content: Text(l10n.profileLogOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            child: Text(l10n.profileLogOut),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
