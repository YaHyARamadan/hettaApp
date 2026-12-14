import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';

enum LedgerKind {
  collected,
  transfer,
  earning,
  settlement,

  /// Money a rider owes after a fraud report.
  penalty,

  /// Money the admin paid the rider out of their wallet.
  withdrawal;

  static LedgerKind parse(Object? value) =>
      LedgerKind.values.asNameMap()['$value'] ?? LedgerKind.collected;
}

/// One line of the rider's statement.
final class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.id,
    required this.kind,
    required this.method,
    required this.amountInPiasters,
    required this.createdAt,
    this.orderId,
    this.reference = '',
    this.status = PaymentRecordStatus.confirmed,
    this.walletInPiasters = 0,
    this.note = '',
  });

  final String id;
  final LedgerKind kind;
  final String method;
  final int amountInPiasters;
  final DateTime createdAt;
  final String? orderId;
  final String reference;
  final PaymentRecordStatus status;

  /// What the line did to the wallet, plus or minus (0 for lines before
  /// the wallet, and for the cash and transfers of an order).
  final int walletInPiasters;
  final String note;

  @override
  List<Object?> get props => [
    id,
    kind,
    method,
    amountInPiasters,
    createdAt,
    orderId,
    reference,
    status,
    walletInPiasters,
    note,
  ];
}
