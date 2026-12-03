import 'package:equatable/equatable.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';

/// An order as a row in the orders list.
final class OrderSummary extends Equatable {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.totalInPiasters,
    required this.itemCount,
    this.imageUrl = '',
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final int totalInPiasters;
  final int itemCount;

  /// Picture of the first product in the order, empty when it has none.
  final String imageUrl;

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    totalInPiasters,
    itemCount,
    imageUrl,
  ];
}
