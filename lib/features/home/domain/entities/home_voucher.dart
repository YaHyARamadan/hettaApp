import 'package:equatable/equatable.dart';

/// A Hetta-wide promo code the admin chose to show on the home page.
final class HomeVoucher extends Equatable {
  const HomeVoucher({
    required this.code,
    required this.percentOff,
    this.onDelivery = false,
    this.expiresAt,
  });

  final String code;
  final int percentOff;

  /// Off the delivery fee; otherwise off the items.
  final bool onDelivery;

  /// The last moment it works; null when it never ends.
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [code, percentOff, onDelivery, expiresAt];
}
