import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:material_ui/material_ui.dart';

/// What the admin can do to an account.
enum AccountAction { credit, restore, suspend, ban, delete }

/// The account's actions; returns the one the admin picked. Admin
/// accounts only get credit: the server refuses the rest.
class AccountActionsSheet extends StatelessWidget {
  const AccountActionsSheet({super.key, required this.account});

  final ManagedAccount account;

  static Future<AccountAction?> show(
    BuildContext context,
    ManagedAccount account,
  ) => showModalBottomSheet<AccountAction>(
    context: context,
    showDragHandle: true,
    builder: (_) => AccountActionsSheet(account: account),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AccountStatus status = account.status;
    final List<(AccountAction, IconData, String, Color)> actions = [
      (
        AccountAction.credit,
        AppIcons.credit,
        l10n.creditGrantTitle,
        AppColors.success,
      ),
      if (!account.isAdmin) ...[
        if (status != AccountStatus.active)
          (
            AccountAction.restore,
            AppIcons.check,
            l10n.accountRestore,
            AppColors.success,
          ),
        if (status == AccountStatus.active)
          (
            AccountAction.suspend,
            AppIcons.pause,
            l10n.accountSuspend,
            AppColors.warning,
          ),
        if (status != AccountStatus.banned)
          (AccountAction.ban, AppIcons.block, l10n.accountBan, AppColors.error),
        (
          AccountAction.delete,
          AppIcons.delete,
          l10n.accountDelete,
          AppColors.error,
        ),
      ],
    ];
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              account.fullName.isEmpty ? account.email : account.fullName,
              style: AppTextStyles.title,
            ),
          ),
          for (final (action, icon, label, color) in actions)
            ListTile(
              leading: Icon(icon, color: color),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(action),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
