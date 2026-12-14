import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';

/// What to tell the rider when an action fails: the database's reasons
/// in their words, anything else as the usual network or server message.
abstract final class RiderFailureText {
  static String of(AppLocalizations l10n, Failure failure) {
    final String message = failure.message;
    return switch (failure) {
      ValidationFailure() when message == 'photo' => l10n.riderPhotoNeeded,
      ValidationFailure() when message == 'raise' => l10n.riderRaiseInvalid,
      ValidationFailure() when message == 'purchase' => l10n.riderPurchaseFirst,
      ValidationFailure() when message == 'purchase amount' =>
        l10n.riderPurchaseInvalid,
      ValidationFailure() when message == 'amount' =>
        l10n.walletWithdrawInvalid,
      ValidationFailure() when message == 'withdraw' =>
        l10n.walletWithdrawNotNow,
      ServerFailure() when message.contains('wallet below limit') =>
        l10n.riderWalletBlocked,
      ServerFailure()
          when message.contains('more than the balance') ||
              message.contains('invalid amount') =>
        l10n.walletWithdrawInvalid,
      ServerFailure()
          when message.contains('a withdrawal is waiting') ||
              message.contains('too soon') ||
              message.contains('no withdrawal is waiting') =>
        l10n.walletWithdrawNotNow,
      ServerFailure() when message.contains('purchase amount required') =>
        l10n.riderPurchaseFirst,
      ServerFailure() when message.contains('photo required') =>
        l10n.riderPhotoNeeded,
      ServerFailure()
          when message.contains('no longer available') ||
              message.contains('order is closed') =>
        l10n.riderOrderGone,
      ServerFailure() when message.contains('offline') =>
        l10n.riderGoOnlineFirst,
      ServerFailure() when message.contains('account suspended') =>
        l10n.accountBlocked,
      ServerFailure() when message.contains('invalid price') =>
        l10n.riderRaiseInvalid,
      ServerFailure() when message.contains('raise is too high') =>
        l10n.riderRaiseTooHigh,
      ServerFailure() when message.contains('waiting for the customer') =>
        l10n.riderWaitingPrice,
      ServerFailure()
          when message.contains('no open price') ||
              message.contains('price is no longer open') =>
        l10n.riderOfferClosed,
      _ => failureMessage(l10n, failure),
    };
  }
}
