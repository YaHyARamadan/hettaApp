import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// What the rider works from: the orders they can see and, when known,
/// where they are (for the distance to each pickup).
final class RiderBoard extends Equatable {
  const RiderBoard({this.orders = const [], this.here});

  final List<StaffOrder> orders;
  final GeoPoint? here;

  /// Open orders nobody took, and the ones the rider asked a price for.
  List<StaffOrder> get available => [
    for (final StaffOrder order in orders)
      if (!order.hasRider || order.isMyPendingOffer) order,
  ];

  /// Orders the rider carries now.
  List<StaffOrder> get active => [
    for (final StaffOrder order in orders)
      if (order.isMine && order.status.isActive) order,
  ];

  /// Orders the rider delivered, or that were cancelled while theirs.
  List<StaffOrder> get history => [
    for (final StaffOrder order in orders)
      if (order.isMine && !order.status.isActive) order,
  ];

  StaffOrder? byId(String id) {
    for (final StaffOrder order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  /// Road km from the rider to where [order] is picked up, roughly (the
  /// straight line and a third more, as the company prices it).
  double? kmToPickup(StaffOrder order) {
    final GeoPoint? from = here;
    final GeoPoint? to = order.pickupPoint;
    if (from == null || to == null) return null;
    return from.distanceKmTo(to) * roadFactor;
  }

  static const double roadFactor = 1.3;

  @override
  List<Object?> get props => [orders, here];
}
