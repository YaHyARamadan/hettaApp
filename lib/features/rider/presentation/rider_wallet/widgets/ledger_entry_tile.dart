import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// A statement line: what kind, which order, when, and what it did to the
/// wallet (+ in green, − in red). Money that only passed through the
/// rider's hands (cash and transfers of an order) shows without a sign.
class LedgerEntryTile extends StatelessWidget {
  const LedgerEntryTile({super.key, required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final int wallet = entry.walletInPiasters;
    // A cash order: the rider kept the delivery money, so the line takes
    // the company's part out of the wallet.
    final bool commission = entry.kind == LedgerKind.earning && wallet < 0;
    final String kind = switch (entry.kind) {
      LedgerKind.collected => l10n.ledgerCollected,
      LedgerKind.transfer => l10n.ledgerTransfer,
      LedgerKind.earning when commission => l10n.ledgerCommission,
      LedgerKind.earning => l10n.ledgerEarning,
      LedgerKind.settlement => l10n.ledgerSettlement,
      LedgerKind.penalty => l10n.ledgerPenalty,
      LedgerKind.withdrawal => l10n.ledgerWithdrawal,
    };
    final String? orderId = entry.orderId;
    final Color tone = wallet > 0
        ? AppColors.readableOn(AppColors.surface, AppColors.success)
        : AppColors.readableOn(AppColors.surface, AppColors.error);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.riderTile,
        // The tile stays cream in both looks, so the icon stays dark.
        foregroundColor: AppColors.onPrimary,
        child: Icon(PaymentMethodText.icon(entry.method)),
      ),
      title: Text(
        [kind, if (orderId != null) l10n.ledgerOrder(orderId)].join(' · '),
        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          Formatters.formatDateTime(entry.createdAt),
          if (commission) l10n.ledgerEarned(money(entry.amountInPiasters)),
          if (entry.status != PaymentRecordStatus.confirmed)
            PaymentMethodText.status(l10n, entry.status),
          if (entry.note.isNotEmpty) entry.note,
        ].join(' · '),
        style: AppTextStyles.caption.copyWith(
          color: entry.status == PaymentRecordStatus.disputed
              ? AppColors.error
              : null,
        ),
      ),
      trailing: Text(
        wallet == 0
            ? money(entry.amountInPiasters)
            : '${wallet > 0 ? '+' : '−'}${money(wallet.abs())}',
        style: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w700,
          color: wallet == 0 ? null : tone,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
