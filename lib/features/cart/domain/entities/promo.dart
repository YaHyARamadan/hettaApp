import 'package:equatable/equatable.dart';

/// A promo code: a percent off the items, or off the delivery fee; some are
/// for one store only.
final class Promo extends Equatable {
  const Promo({required this.percent, this.onDelivery = false, this.storeId});

  static const Promo none = Promo(percent: 0);

  final int percent;
  final bool onDelivery;
  final String? storeId;

  @override
  List<Object?> get props => [percent, onDelivery, storeId];
}
