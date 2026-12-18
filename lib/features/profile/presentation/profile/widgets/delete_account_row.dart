import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/accounts/presentation/delete_account/delete_account_cubit.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_menu_row.dart';
import 'package:material_ui/material_ui.dart';

/// "Delete my account": two confirmations, then the server erases the
/// account and [onDeleted] signs out.
class DeleteAccountRow extends StatelessWidget {
  const DeleteAccountRow({super.key, required this.onDeleted});

  final VoidCallback onDeleted;

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool sure = await AppConfirmDialog.show(
      context,
      title: l10n.deleteMyAccountTitle,
      message: l10n.deleteMyAccountBody,
      confirmLabel: l10n.deleteMyAccountConfirm,
      icon: AppIcons.delete,
      destructive: true,
    );
    if (!sure || !context.mounted) return;
    final DeleteAccountCubit cubit = DeleteAccountCubit();
    final Failure? failure = await cubit.delete();
    await cubit.close();
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(context, l10n.deleteMyAccountDone);
      onDeleted();
    } else {
      AppSnackBar.error(
        context,
        failure.message.contains('open orders')
            ? l10n.accountHasOpenOrders
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileMenuRow(
      icon: AppIcons.delete,
      label: AppLocalizations.of(context).deleteMyAccountTitle,
      danger: true,
      onTap: () => _delete(context),
    );
  }
}
