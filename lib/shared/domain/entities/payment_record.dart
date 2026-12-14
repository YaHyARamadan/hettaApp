import 'package:equatable/equatable.dart';

enum PaymentRecordStatus {
  /// A transfer the customer has not confirmed yet.
  pending,
  confirmed,

  /// The customer said it was not them: a report was opened.
  disputed;

  static PaymentRecordStatus parse(Object? value) =>
      PaymentRecordStatus.values.asNameMap()['$value'] ??
      PaymentRecordStatus.confirmed;
}

/// Money a rider took for an order: cash, or an InstaPay / Vodafone Cash
/// transfer with its reference. Every one shows in the order chat.
final class PaymentRecord extends Equatable {
  const PaymentRecord({
    required this.id,
    required this.method,
    required this.amountInPiasters,
    this.reference = '',
    this.status = PaymentRecordStatus.confirmed,
  });

  final String id;

  /// The payment method id: cash, card, instapay or vodafone_cash.
  final String method;
  final int amountInPiasters;
  final String reference;
  final PaymentRecordStatus status;

  bool get isTransfer => method == 'instapay' || method == 'vodafone_cash';

  @override
  List<Object?> get props => [id, method, amountInPiasters, reference, status];
}
