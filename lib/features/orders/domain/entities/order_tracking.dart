import 'package:equatable/equatable.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';

final class OrderTracking extends Equatable {
  const OrderTracking({
    required this.orderId,
    required this.status,
    required this.etaMinutes,
    required this.rider,
    required this.items,
    this.map = const TrackingMap(),
  });

  final String orderId;
  final OrderStatus status;
  final int etaMinutes;
  final Rider? rider;
  final List<OrderItem> items;
  final TrackingMap map;

  @override
  List<Object?> get props => [orderId, status, etaMinutes, rider, items, map];
}
