import 'package:equatable/equatable.dart';

/// A promo code: a percent off the items or off the delivery fee, for the
/// whole app or one store, with an optional end date and use limit.
final class PromoCode extends Equatable {
  const PromoCode({
    this.code = '',
    this.percentOff = 10,
    this.onDelivery = false,
    this.storeId,
    this.expiresAt,
    this.maxUses,
    this.used = 0,
    this.active = true,
  });

  final String code;
  final int percentOff;
  final bool onDelivery;
  final String? storeId;
  final DateTime? expiresAt;
  final int? maxUses;
  final int used;
  final bool active;

  @override
  List<Object?> get props => [
    code,
    percentOff,
    onDelivery,
    storeId,
    expiresAt,
    maxUses,
    used,
    active,
  ];
}
