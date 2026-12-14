import 'package:equatable/equatable.dart';

enum WithdrawalStatus {
  pending,
  approved,
  refused,
  cancelled;

  static WithdrawalStatus parse(Object? value) =>
      WithdrawalStatus.values.asNameMap()['$value'] ?? WithdrawalStatus.pending;
}

/// A rider asking to be paid part of their wallet (migration 0033).
final class WithdrawalRequest extends Equatable {
  const WithdrawalRequest({
    required this.id,
    required this.riderId,
    required this.riderName,
    required this.amountInPiasters,
    required this.createdAt,
    this.riderPhone = '',
    this.status = WithdrawalStatus.pending,
    this.note = '',
    this.decidedAt,
    this.balanceInPiasters = 0,
  });

  final String id;
  final String riderId;
  final String riderName;
  final String riderPhone;
  final int amountInPiasters;
  final WithdrawalStatus status;

  /// The admin's note: how it was paid, or why it was refused.
  final String note;
  final DateTime createdAt;
  final DateTime? decidedAt;

  /// The rider's wallet now, to check the request still fits.
  final int balanceInPiasters;

  bool get fitsBalance => amountInPiasters <= balanceInPiasters;

  @override
  List<Object?> get props => [
    id,
    riderId,
    riderName,
    riderPhone,
    amountInPiasters,
    status,
    note,
    createdAt,
    decidedAt,
    balanceInPiasters,
  ];
}
