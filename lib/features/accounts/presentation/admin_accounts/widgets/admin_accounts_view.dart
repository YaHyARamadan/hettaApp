import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_search_field.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/cubit/admin_accounts_cubit.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/account_actions_sheet.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/account_tile.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/grant_credit_sheet.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/reason_sheet.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// Every account, searched by email, name or phone, with the admin's
/// actions: credit, suspend, ban, restore and delete.
class AdminAccountsView extends StatelessWidget {
  const AdminAccountsView({super.key});

  String _failureText(AppLocalizations l10n, Failure failure) {
    final String text = failure.message.toLowerCase();
    if (failure is ValidationFailure) return l10n.accountActionInvalid;
    if (text.contains('open orders')) return l10n.accountHasOpenOrders;
    if (text.contains('below zero')) return l10n.accountActionInvalid;
    return failureMessage(l10n, failure);
  }

  Future<void> _act(BuildContext context, ManagedAccount account) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminAccountsCubit cubit = context.read<AdminAccountsCubit>();
    final AccountAction? action = await AccountActionsSheet.show(
      context,
      account,
    );
    if (action == null || !context.mounted) return;

    Future<Failure?>? run;
    switch (action) {
      case AccountAction.credit:
        final (int, String)? grant = await GrantCreditSheet.show(
          context,
          account,
        );
        if (grant == null) return;
        run = cubit.grantCredit(account, grant.$1, grant.$2);
      case AccountAction.restore:
        final bool sure = await AppConfirmDialog.show(
          context,
          title: l10n.accountRestore,
          message: l10n.accountRestoreMessage,
          confirmLabel: l10n.accountRestore,
          icon: AppIcons.check,
        );
        if (!sure) return;
        run = cubit.setStatus(account, AccountStatus.active, '');
      case AccountAction.suspend || AccountAction.ban:
        final bool ban = action == AccountAction.ban;
        final String? reason = await ReasonSheet.show(
          context,
          title: ban ? l10n.accountBan : l10n.accountSuspend,
          message: ban ? l10n.accountBanMessage : l10n.accountSuspendMessage,
          confirmLabel: ban ? l10n.accountBan : l10n.accountSuspend,
        );
        if (reason == null) return;
        run = cubit.setStatus(
          account,
          ban ? AccountStatus.banned : AccountStatus.suspended,
          reason,
        );
      case AccountAction.delete:
        final String? reason = await ReasonSheet.show(
          context,
          title: l10n.accountDelete,
          message: l10n.accountDeleteMessage,
          confirmLabel: l10n.accountDelete,
        );
        if (reason == null || !context.mounted) return;
        final bool sure = await AppConfirmDialog.show(
          context,
          title: l10n.accountDelete,
          message: l10n.accountDeleteConfirm(account.email),
          confirmLabel: l10n.accountDelete,
          icon: AppIcons.delete,
          destructive: true,
        );
        if (!sure) return;
        run = cubit.delete(account, reason);
    }
    final Failure? failure = await run;
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(context, l10n.accountActionDone);
    } else {
      AppSnackBar.error(context, _failureText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminAccountsCubit cubit = context.read<AdminAccountsCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          AppSearchField(hint: l10n.accountSearchHint, onChanged: cubit.search),
          const SizedBox(height: 12),
          BlocBuilder<AdminAccountsCubit, LoadState<List<ManagedAccount>>>(
            builder: (context, state) => AppLoadStateView<List<ManagedAccount>>(
              state: state,
              loading: const SkeletonBox(height: 240),
              onRetry: cubit.load,
              isEmpty: (accounts) => accounts.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.person,
                message: l10n.accountNoResults,
              ),
              builder: (accounts) => Column(
                children: [
                  for (final ManagedAccount account in accounts)
                    AccountTile(
                      account: account,
                      onTap: () => _act(context, account),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
