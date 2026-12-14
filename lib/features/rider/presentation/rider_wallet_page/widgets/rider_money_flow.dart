import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_money_flow_row.dart';
import 'package:material_ui/material_ui.dart';

/// Where the period's money came from and went: earnings, the company's
/// share of cash, cash and transfers taken, withdrawals, penalties and
/// hand-ins, then the net change of the wallet. Lines that moved the
/// wallet carry a sign; cash and transfers only passed through the
/// rider's hands. Empty lines other than earnings are left out.
class RiderMoneyFlow extends StatelessWidget {
  const RiderMoneyFlow({super.key, required this.stats});

  final RiderWalletStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final List<(IconData, String, int, String, Color)> lines = [
      (
        AppIcons.trending,
        l10n.walletFlowEarnings,
        stats.earningsInPiasters,
        '',
        AppColors.success,
      ),
      (
        AppIcons.partner,
        l10n.walletFlowCommission,
        stats.commissionInPiasters,
        '−',
        AppColors.warning,
      ),
      (
        AppIcons.cash,
        l10n.walletFlowCollected,
        stats.collectedInPiasters,
        '',
        AppColors.ink500,
      ),
      (
        AppIcons.instapay,
        l10n.walletFlowTransfers,
        stats.transfersInPiasters,
        '',
        AppColors.info,
      ),
      (
        AppIcons.wallet,
        l10n.walletFlowWithdrawn,
        stats.withdrawnInPiasters,
        '−',
        AppColors.accent,
      ),
      (
        AppIcons.warning,
        l10n.walletFlowPenalties,
        stats.penaltiesInPiasters,
        '−',
        AppColors.error,
      ),
      (
        AppIcons.receipt,
        l10n.walletFlowSettled,
        stats.settledInPiasters,
        '+',
        AppColors.success,
      ),
    ];
    final List<(IconData, String, int, String, Color)> shown = [
      lines.first,
      ...lines.skip(1).where((line) => line.$3 > 0),
    ];
    final int top = shown.fold(
      0,
      (best, line) => line.$3 > best ? line.$3 : best,
    );
    final int net = stats.walletNetInPiasters;
    return AppSurfaceCard(
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.walletFlowTitle,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 8),
          for (final (icon, label, amount, sign, tint) in shown)
            RiderMoneyFlowRow(
              icon: icon,
              label: label,
              amount: '$sign${money(amount)}',
              fraction: top == 0 ? 0 : amount / top,
              tint: tint,
            ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.walletFlowNet,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink900,
                  ),
                ),
              ),
              Text(
                '${net > 0
                    ? '+'
                    : net < 0
                    ? '−'
                    : ''}${money(net.abs())}',
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: net < 0
                      ? AppColors.readableOn(AppColors.surface, AppColors.error)
                      : AppColors.readableOn(
                          AppColors.surface,
                          AppColors.success,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
