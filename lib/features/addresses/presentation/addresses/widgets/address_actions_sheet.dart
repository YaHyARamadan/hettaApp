import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose to do with an address.
enum AddressAction { makeDefault, delete }

/// A bottom sheet with the things you can do to one address.
abstract final class AddressActionsSheet {
  /// Returns the action to run, or null when the user backed out. Deleting is
  /// confirmed here first.
  static Future<AddressAction?> show(
    BuildContext context,
    Address address,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddressAction? picked = await showModalBottomSheet<AddressAction>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!address.isDefault)
              ListTile(
                leading: const Icon(AppIcons.check),
                title: Text(l10n.addressMakeDefault),
                onTap: () =>
                    Navigator.of(context).pop(AddressAction.makeDefault),
              ),
            ListTile(
              leading: const Icon(AppIcons.delete, color: AppColors.error),
              title: Text(
                l10n.addressDelete,
                style: const TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.of(context).pop(AddressAction.delete),
            ),
          ],
        ),
      ),
    );
    if (picked != AddressAction.delete || !context.mounted) return picked;
    final bool confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.addressDeleteTitle,
      message: l10n.addressDeleteMessage(address.label),
      confirmLabel: l10n.addressDelete,
      icon: AppIcons.delete,
      destructive: true,
    );
    return confirmed ? AddressAction.delete : null;
  }
}
