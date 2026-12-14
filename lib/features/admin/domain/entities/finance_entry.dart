import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';

/// One money record as the admin reviews it: who, which order, how much,
/// and whether something looks wrong.
final class FinanceEntry extends Equatable {
  const FinanceEntry({
    required this.id,
    required this.createdAt,
    required this.riderId,
    required this.riderName,
    required this.kind,
    required this.method,
    required this.amountInPiasters,
    this.orderId,
    this.customerName = '',
    this.reference = '',
    this.status = PaymentRecordStatus.confirmed,
    this.orderTotalInPiasters,
    this.flagged = false,
  });

  final String id;
  final DateTime createdAt;
  final String riderId;
  final String riderName;

  /// collected, transfer, earning or settlement.
  final String kind;
  final String method;
  final int amountInPiasters;
  final String? orderId;
  final String customerName;
  final String reference;
  final PaymentRecordStatus status;
  final int? orderTotalInPiasters;

  /// Disputed, a different amount than the order, or a transfer nobody
  /// confirmed for a day.
  final bool flagged;

  bool get amountDiffers =>
      (kind == 'collected' || kind == 'transfer') &&
      orderTotalInPiasters != null &&
      orderTotalInPiasters != amountInPiasters;

  @override
  List<Object?> get props => [
    id,
    createdAt,
    riderId,
    riderName,
    kind,
    method,
    amountInPiasters,
    orderId,
    customerName,
    reference,
    status,
    orderTotalInPiasters,
    flagged,
  ];
}
