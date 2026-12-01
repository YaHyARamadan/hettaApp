import 'package:equatable/equatable.dart';

enum PaymentMethodType { cash, card, wallet }

final class PaymentMethod extends Equatable {
  const PaymentMethod({required this.id, required this.type});

  final String id;
  final PaymentMethodType type;

  @override
  List<Object?> get props => [id, type];
}
