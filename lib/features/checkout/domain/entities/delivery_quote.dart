import 'package:equatable/equatable.dart';

/// The delivery price the server will charge for this cart and address:
/// the road distance, the fee after any delivery offer, and whether the
/// delivery is free (Plus, or a big enough order).
final class DeliveryQuote extends Equatable {
  const DeliveryQuote({
    required this.feeInPiasters,
    required this.fullFeeInPiasters,
    this.distanceKm,
    this.isFree = false,
    this.adjustPercent = 0,
  });

  /// What the customer pays for delivery.
  final int feeInPiasters;

  /// The fee before free delivery, to show what was saved.
  final int fullFeeInPiasters;

  /// Null when the pickup point or the address has no location.
  final double? distanceKm;
  final bool isFree;

  /// The admin's delivery offer (negative) or surcharge (positive).
  final int adjustPercent;

  @override
  List<Object?> get props => [
    feeInPiasters,
    fullFeeInPiasters,
    distanceKm,
    isFree,
    adjustPercent,
  ];
}

/// What a quote depends on.
final class DeliveryQuoteRequest extends Equatable {
  const DeliveryQuoteRequest({
    required this.addressId,
    required this.subtotalInPiasters,
    this.storeId,
    this.pickupLatitude,
    this.pickupLongitude,
    this.isPrivate = false,
  });

  final String addressId;
  final int subtotalInPiasters;
  final String? storeId;
  final double? pickupLatitude;
  final double? pickupLongitude;

  /// A private order: the rider buys the items, so the trip costs more
  /// than a plain delivery.
  final bool isPrivate;

  @override
  List<Object?> get props => [
    addressId,
    subtotalInPiasters,
    storeId,
    pickupLatitude,
    pickupLongitude,
    isPrivate,
  ];
}
