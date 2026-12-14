import 'package:equatable/equatable.dart';

/// The rules of the riders' wallets the admin sets (migration 0031).
final class WalletSettings extends Equatable {
  const WalletSettings({
    this.minBalanceInPiasters = -10000,
    this.withdrawalDays = 7,
  });

  /// Under this balance a rider takes no new orders until they pay what
  /// they owe. Zero or below: -10000 is -100 EGP.
  final int minBalanceInPiasters;

  /// A rider may ask to withdraw once every this many days (0: any time).
  final int withdrawalDays;

  static const int maxDebtInPiasters = 10000000;
  static const int maxWithdrawalDays = 90;

  bool get isValid =>
      minBalanceInPiasters <= 0 &&
      minBalanceInPiasters >= -maxDebtInPiasters &&
      withdrawalDays >= 0 &&
      withdrawalDays <= maxWithdrawalDays;

  @override
  List<Object?> get props => [minBalanceInPiasters, withdrawalDays];
}
