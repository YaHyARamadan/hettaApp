import 'package:hetta/features/payment/domain/entities/payment_method.dart';

final class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.type,
    this.account = '',
  });

  final String id;
  final String type;
  final String account;

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      PaymentMethodModel(
        id: '${json['id'] ?? ''}',
        type: '${json['type'] ?? ''}',
        account: '${json['account'] ?? ''}'.trim(),
      );

  /// Returns null for a method type this app version doesn't know, so the
  /// list can skip it instead of showing a broken row.
  PaymentMethod? toEntity() {
    final PaymentMethodType? methodType = PaymentMethodType.parse(type);
    return methodType == null
        ? null
        : PaymentMethod(id: id, type: methodType, account: account);
  }
}
