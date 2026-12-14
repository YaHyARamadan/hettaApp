import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_line.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_withdraw_sheet.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:material_ui/material_ui.dart';

/// What the rider can or must do about their wallet now: pay what they
/// owe, wait for (or take back) a withdrawal, or ask for one.
class RiderWalletStatusBox extends StatelessWidget {
  const RiderWalletStatusBox({super.key, required this.wallet});

  final RiderWallet wallet;

  Future<void> _withdraw(BuildContext context) async {
    final RiderWalletCubit cubit = context.read<RiderWalletCubit>();
    final String sent = AppLocalizations.of(context).walletWithdrawSent;
    final int? amount = await RiderWithdrawSheet.show(context, wallet);
    if (amount == null || !context.mounted) return;
    if (await RiderActionRunner.run(
          context,
          () => cubit.requestWithdrawal(amount),
        ) &&
        context.mounted) {
      AppSnackBar.success(context, sent);
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final RiderWalletCubit cubit = context.read<RiderWalletCubit>();
    await RiderActionRunner.run(context, cubit.cancelWithdrawal);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final String limit = money(-wallet.minBalanceInPiasters);
    final DateTime? next = wallet.nextWithdrawalAt;
    return switch (wallet.statusAt(DateTime.now())) {
      WalletStatus.blocked => RiderWalletLine(
        icon: AppIcons.warning,
        text: l10n.walletBlockedNote(limit),
        alert: true,
      ),
      WalletStatus.withdrawalWaiting => RiderWalletLine(
        icon: AppIcons.timer,
        text: l10n.walletWithdrawWaiting(
          money(wallet.pendingWithdrawalInPiasters),
        ),
        action: TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.primaryInk),
          onPressed: () => _cancel(context),
          child: Text(l10n.walletWithdrawCancel),
        ),
      ),
      WalletStatus.owes => RiderWalletLine(
        icon: AppIcons.info,
        text: l10n.walletOwesNote(limit),
      ),
      WalletStatus.canWithdraw => AppButton(
        label: l10n.walletWithdraw,
        trailingIcon: AppIcons.cash,
        onPressed: () => _withdraw(context),
      ),
      WalletStatus.withdrawLater => RiderWalletLine(
        icon: AppIcons.timer,
        text: l10n.walletWithdrawFrom(
          next == null ? '' : Formatters.formatDateTime(next),
        ),
      ),
      WalletStatus.clear => RiderWalletLine(
        icon: AppIcons.check,
        text: l10n.walletSettled,
      ),
    };
  }
}
