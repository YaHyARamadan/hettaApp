import 'package:equatable/equatable.dart';

/// What happens to the rider's account after a money report.
enum RiderAction {
  none,
  suspend,
  ban;

  String get wire => name;
}

/// The admin's decision on a money report: credit for the customer, the
/// same amount owed by the rider, and the rider's account.
final class MoneyDecision extends Equatable {
  const MoneyDecision({
    required this.refundInPiasters,
    required this.chargeRider,
    required this.riderAction,
    this.note = '',
  });

  /// Added to the customer's Hetta credit; 0 for none.
  final int refundInPiasters;

  /// The refund becomes a penalty in the rider's wallet.
  final bool chargeRider;
  final RiderAction riderAction;
  final String note;

  @override
  List<Object?> get props => [refundInPiasters, chargeRider, riderAction, note];
}
