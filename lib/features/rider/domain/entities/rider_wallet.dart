import 'package:equatable/equatable.dart';

/// What the wallet card tells the rider, most urgent first.
enum WalletStatus {
  /// At or below the limit: no orders until they pay.
  blocked,

  /// A withdrawal is waiting for the admin.
  withdrawalWaiting,

  /// They owe the company, still above the limit.
  owes,

  /// A positive balance they may ask to withdraw now.
  canWithdraw,

  /// A positive balance, but the next withdrawal is not due yet.
  withdrawLater,

  /// Nothing owed and nothing to withdraw.
  clear,
}

/// The rider's money: today at a glance, and the wallet (migration 0033).
///
/// The wallet starts at 0. A cash order takes the company's part of the
/// delivery money out of it; an order paid online puts the rider's share
/// in. At or below [minBalanceInPiasters] the rider takes no orders until
/// they pay; a positive balance can be withdrawn.
final class RiderWallet extends Equatable {
  const RiderWallet({
    this.todayCollectedInPiasters = 0,
    this.todayTransfersInPiasters = 0,
    this.todayEarningsInPiasters = 0,
    this.todayOrders = 0,
    this.balanceDueInPiasters = 0,
    this.settledInPiasters = 0,
    this.balanceInPiasters = 0,
    this.minBalanceInPiasters = -10000,
    this.blocked = false,
    this.withdrawalDays = 7,
    this.pendingWithdrawalInPiasters = 0,
    this.nextWithdrawalAt,
  });

  /// Cash (and card) taken from customers today.
  final int todayCollectedInPiasters;

  /// InstaPay and Vodafone Cash transfers recorded today.
  final int todayTransfersInPiasters;

  /// What the rider earned today on delivered orders.
  final int todayEarningsInPiasters;
  final int todayOrders;

  /// The older count: cash collected minus earnings minus what was handed
  /// in. Kept for the admin's review; the wallet is [balanceInPiasters].
  final int balanceDueInPiasters;
  final int settledInPiasters;

  /// The wallet: positive is the rider's, negative is what they owe.
  final int balanceInPiasters;

  /// The admin's limit: at or below it the rider takes no orders.
  final int minBalanceInPiasters;
  final bool blocked;

  /// A rider may ask to withdraw once every this many days (0: any time).
  final int withdrawalDays;

  /// A withdrawal waiting for the admin, or 0.
  final int pendingWithdrawalInPiasters;

  /// When the rider may ask for the next withdrawal; null if they never
  /// asked.
  final DateTime? nextWithdrawalAt;

  /// The smallest withdrawal: 1 EGP.
  static const int minWithdrawalInPiasters = 100;

  /// Everything that passed through the rider's hands today.
  int get todayTotalInPiasters =>
      todayCollectedInPiasters + todayTransfersInPiasters;

  bool get hasPendingWithdrawal => pendingWithdrawalInPiasters > 0;

  /// Whether the rider may ask to withdraw now.
  bool canWithdraw(DateTime now) {
    final DateTime? next = nextWithdrawalAt;
    return !hasPendingWithdrawal &&
        balanceInPiasters >= minWithdrawalInPiasters &&
        (next == null || !next.isAfter(now));
  }

  WalletStatus statusAt(DateTime now) {
    if (blocked) return WalletStatus.blocked;
    if (hasPendingWithdrawal) return WalletStatus.withdrawalWaiting;
    if (balanceInPiasters < 0) return WalletStatus.owes;
    if (canWithdraw(now)) return WalletStatus.canWithdraw;
    if (balanceInPiasters >= minWithdrawalInPiasters) {
      return WalletStatus.withdrawLater;
    }
    return WalletStatus.clear;
  }

  @override
  List<Object?> get props => [
    todayCollectedInPiasters,
    todayTransfersInPiasters,
    todayEarningsInPiasters,
    todayOrders,
    balanceDueInPiasters,
    settledInPiasters,
    balanceInPiasters,
    minBalanceInPiasters,
    blocked,
    withdrawalDays,
    pendingWithdrawalInPiasters,
    nextWithdrawalAt,
  ];
}
