import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Asks to confirm logging out, since it ends the session.
abstract final class LogOutDialog {
  /// Shows the dialog and returns true when the user confirmed.
  static Future<bool> confirm(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppConfirmDialog.show(
      context,
      title: l10n.profileLogOutConfirmTitle,
      message: l10n.profileLogOutConfirmBody,
      confirmLabel: l10n.profileLogOut,
      icon: Icons.logout_rounded,
      destructive: true,
    );
  }
}
