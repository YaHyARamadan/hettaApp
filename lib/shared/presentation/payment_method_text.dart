import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:material_ui/material_ui.dart';

/// Names and icons of payment method ids (cash, card, instapay,
/// vodafone_cash), for the chat, the rider's wallet and the admin review.
abstract final class PaymentMethodText {
  static String name(AppLocalizations l10n, String method) => switch (method) {
    'instapay' => l10n.paymentInstapayTitle,
    'vodafone_cash' => l10n.paymentVodafoneTitle,
    'card' => l10n.paymentCardTitle,
    'wallet' => l10n.paymentWalletTitle,
    _ => l10n.paymentCashTitle,
  };

  static IconData icon(String method) => switch (method) {
    'instapay' => AppIcons.instapay,
    'vodafone_cash' => AppIcons.vodafoneCash,
    'card' => AppIcons.card,
    'wallet' => AppIcons.wallet,
    _ => AppIcons.cash,
  };

  static String status(AppLocalizations l10n, PaymentRecordStatus status) =>
      switch (status) {
        PaymentRecordStatus.pending => l10n.paymentPending,
        PaymentRecordStatus.confirmed => l10n.paymentConfirmed,
        PaymentRecordStatus.disputed => l10n.paymentDisputed,
      };
}
