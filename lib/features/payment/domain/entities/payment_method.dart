import 'package:equatable/equatable.dart';

/// How a customer can pay. [wallet] is kept for old rows; the database no
/// longer offers it.
enum PaymentMethodType {
  cash,
  card,
  wallet,
  instapay,
  vodafoneCash;

  /// The value the database stores.
  String get wire => this == vodafoneCash ? 'vodafone_cash' : name;

  static PaymentMethodType? parse(String value) => switch (value) {
    'vodafone_cash' => vodafoneCash,
    _ => PaymentMethodType.values.asNameMap()[value],
  };
}

final class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.type,
    this.account = '',
  });

  final String id;
  final PaymentMethodType type;

  /// Where a transfer goes: the InstaPay address or the Vodafone Cash
  /// number. Empty when the shop has not set one yet.
  final String account;

  /// InstaPay and Vodafone Cash: the customer transfers first and gives the
  /// transfer details with the order.
  bool get needsTransfer =>
      type == PaymentMethodType.instapay ||
      type == PaymentMethodType.vodafoneCash;

  @override
  List<Object?> get props => [id, type, account];
}
