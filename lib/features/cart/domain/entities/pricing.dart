import 'package:equatable/equatable.dart';

/// The delivery rules the shop runs on, read from the database: what delivery
/// costs, from which subtotal it is free, how long it takes, and whether the
/// signed-in user is a HETTA Plus member (free delivery).
final class Pricing extends Equatable {
  const Pricing({
    required this.deliveryFeeInPiasters,
    required this.freeDeliveryFromInPiasters,
    required this.etaMinutes,
    required this.isMember,
  });

  /// Until the rules arrive nothing is charged on screen. The server prices
  /// the order either way.
  static const Pricing none = Pricing(
    deliveryFeeInPiasters: 0,
    freeDeliveryFromInPiasters: 0,
    etaMinutes: 0,
    isMember: false,
  );

  final int deliveryFeeInPiasters;
  final int freeDeliveryFromInPiasters;
  final int etaMinutes;
  final bool isMember;

  bool get isLoaded => etaMinutes > 0;

  @override
  List<Object?> get props => [
    deliveryFeeInPiasters,
    freeDeliveryFromInPiasters,
    etaMinutes,
    isMember,
  ];
}
