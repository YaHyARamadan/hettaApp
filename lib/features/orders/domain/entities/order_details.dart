import 'package:equatable/equatable.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';

/// One product line of a placed order, with the price it was bought at.
final class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.unitPriceInPiasters,
    this.optionsLabel = '',
  });

  final String productId;
  final String name;
  final String imageUrl;
  final int quantity;
  final int unitPriceInPiasters;

  /// The size and add-ons it was ordered with, for display.
  final String optionsLabel;

  int get totalInPiasters => unitPriceInPiasters * quantity;

  @override
  List<Object?> get props => [
    productId,
    name,
    imageUrl,
    quantity,
    unitPriceInPiasters,
    optionsLabel,
  ];
}

/// A placed order with its lines and what it cost.
final class OrderDetails extends Equatable {
  const OrderDetails({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.lines,
    required this.subtotalInPiasters,
    required this.deliveryFeeInPiasters,
    required this.discountInPiasters,
    required this.totalInPiasters,
    this.rating,
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final int subtotalInPiasters;
  final int deliveryFeeInPiasters;
  final int discountInPiasters;
  final int totalInPiasters;

  /// The stars the user gave, once they rated it.
  final int? rating;

  OrderDetails withStatus(OrderStatus value) => OrderDetails(
    id: id,
    status: value,
    createdAt: createdAt,
    lines: lines,
    subtotalInPiasters: subtotalInPiasters,
    deliveryFeeInPiasters: deliveryFeeInPiasters,
    discountInPiasters: discountInPiasters,
    totalInPiasters: totalInPiasters,
    rating: rating,
  );

  OrderDetails withRating(int stars) => OrderDetails(
    id: id,
    status: status,
    createdAt: createdAt,
    lines: lines,
    subtotalInPiasters: subtotalInPiasters,
    deliveryFeeInPiasters: deliveryFeeInPiasters,
    discountInPiasters: discountInPiasters,
    totalInPiasters: totalInPiasters,
    rating: stars,
  );

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    lines,
    subtotalInPiasters,
    deliveryFeeInPiasters,
    discountInPiasters,
    totalInPiasters,
    rating,
  ];
}
