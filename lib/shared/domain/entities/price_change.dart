import 'package:equatable/equatable.dart';

enum PriceChangeStatus {
  pending,
  accepted,
  declined;

  static PriceChangeStatus parse(Object? value) =>
      PriceChangeStatus.values.asNameMap()['$value'] ??
      PriceChangeStatus.pending;
}

/// A higher total the rider asked for. The order waits until the customer
/// accepts or declines it; both the question and the answer stay in the
/// order chat.
final class PriceChange extends Equatable {
  const PriceChange({
    required this.id,
    required this.oldTotalInPiasters,
    required this.newTotalInPiasters,
    this.status = PriceChangeStatus.pending,
    this.reason = '',
  });

  final String id;
  final int oldTotalInPiasters;
  final int newTotalInPiasters;
  final PriceChangeStatus status;
  final String reason;

  int get differenceInPiasters => newTotalInPiasters - oldTotalInPiasters;
  bool get isPending => status == PriceChangeStatus.pending;

  @override
  List<Object?> get props => [
    id,
    oldTotalInPiasters,
    newTotalInPiasters,
    status,
    reason,
  ];
}
