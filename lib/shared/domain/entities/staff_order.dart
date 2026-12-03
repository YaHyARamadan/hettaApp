import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

/// An order as the shop's staff see it: who ordered, where it goes and who
/// carries it.
final class StaffOrder extends Equatable {
  const StaffOrder({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.totalInPiasters,
    required this.paymentMethod,
    required this.addressText,
    required this.customerName,
    required this.customerPhone,
    required this.itemCount,
    this.latitude,
    this.longitude,
    this.riderName = '',
    this.hasRider = false,
    this.assignedToMe = false,
    this.pickupLatitude,
    this.pickupLongitude,
    this.pickupLabel = '',
    this.extraFeeInPiasters = 0,
    this.extraFeeStatus = ExtraFeeStatus.none,
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final int totalInPiasters;
  final String paymentMethod;
  final String addressText;
  final String customerName;
  final String customerPhone;
  final int itemCount;
  final double? latitude;
  final double? longitude;
  final String riderName;
  final bool hasRider;

  /// True when the signed-in rider carries this order.
  final bool assignedToMe;

  /// Where the customer asked the order to be bought, when they did.
  final double? pickupLatitude;
  final double? pickupLongitude;
  final String pickupLabel;

  final int extraFeeInPiasters;
  final ExtraFeeStatus extraFeeStatus;

  /// The customer has not answered the rider's extra fee yet.
  bool get awaitingFeeAnswer => extraFeeStatus == ExtraFeeStatus.proposed;

  bool get hasPickup => pickupLatitude != null && pickupLongitude != null;

  bool get hasLocation => latitude != null && longitude != null;

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    totalInPiasters,
    paymentMethod,
    addressText,
    customerName,
    customerPhone,
    itemCount,
    latitude,
    longitude,
    riderName,
    hasRider,
    assignedToMe,
    pickupLatitude,
    pickupLongitude,
    pickupLabel,
    extraFeeInPiasters,
    extraFeeStatus,
  ];
}
