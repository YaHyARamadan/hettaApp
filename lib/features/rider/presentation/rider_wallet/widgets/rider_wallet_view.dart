import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_money_tile.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_statement_sheet.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_status_box.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's wallet: their balance (or what they owe the company), what
/// to do about it, and today's money.
class RiderWalletView extends StatelessWidget {
  const RiderWalletView({super.key, required this.data});

  final RiderWalletData data;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final RiderWallet wallet = data.wallet;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final int balance = wallet.balanceInPiasters;
    final TextStyle caption = AppTextStyles.caption.copyWith(
      color: AppColors.ink700,
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.wallet, color: AppColors.primaryInk),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.walletTitle,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.ink900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryInk,
                ),
                onPressed: () =>
                    RiderStatementSheet.show(context, data.entries),
                icon: const Icon(AppIcons.receipt, size: 18),
                label: Text(l10n.walletStatement),
              ),
            ],
          ),
          Text(
            balance < 0 ? l10n.walletYouOwe : l10n.walletYourBalance,
            style: caption,
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: balance.abs().toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => Text(
              money(value.round()),
              style: AppTextStyles.title.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: balance < 0
                    ? AppColors.readableOn(AppColors.surface, AppColors.error)
                    : AppColors.primaryInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 12),
          RiderWalletStatusBox(wallet: wallet),
          const SizedBox(height: 16),
          Text(l10n.riderToday, style: caption),
          const SizedBox(height: 8),
          Row(
            children: [
              RiderMoneyTile(
                icon: AppIcons.cash,
                label: l10n.walletCollected,
                value: money(wallet.todayCollectedInPiasters),
              ),
              RiderMoneyTile(
                icon: AppIcons.instapay,
                label: l10n.walletTransfers,
                value: money(wallet.todayTransfersInPiasters),
              ),
              RiderMoneyTile(
                icon: AppIcons.trending,
                label: l10n.walletEarnings,
                value: money(wallet.todayEarningsInPiasters),
              ),
              RiderMoneyTile(
                icon: AppIcons.delivery,
                label: l10n.walletOrders,
                value: '${wallet.todayOrders}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
