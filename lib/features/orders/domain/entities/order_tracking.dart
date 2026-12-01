import 'package:equatable/equatable.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';

/// The steps an order goes through, in order.
enum OrderStatus { preparing, onTheWay, delivered }

final class OrderTracking extends Equatable {
  const OrderTracking({
    required this.orderId,
    required this.status,
    required this.etaMinutes,
    required this.rider,
    required this.items,
  });

  final String orderId;
  final OrderStatus status;
  final int etaMinutes;
  final Rider? rider;
  final List<OrderItem> items;

  @override
  List<Object?> get props => [orderId, status, etaMinutes, rider, items];
}
