import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

/// One product line of a placed order, with the price it was bought at.
final class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.unitPriceInPiasters,
    this.optionsLabel = '',
    this.note = '',
  });

  final String productId;
  final String name;
  final String imageUrl;
  final int quantity;
  final int unitPriceInPiasters;

  /// The size and add-ons it was ordered with, for display.
  final String optionsLabel;

  /// What the customer asked for this product; empty for none.
  final String note;

  int get totalInPiasters => unitPriceInPiasters * quantity;

  @override
  List<Object?> get props => [
    productId,
    name,
    imageUrl,
    quantity,
    unitPriceInPiasters,
    optionsLabel,
    note,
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
    this.paymentMethod = 'cash',
    this.addressText = '',
    this.isPrivate = false,
    this.purchasePending = false,
    this.receiptUrl,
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

  /// How it is paid: cash, card, wallet, instapay or vodafone_cash.
  final String paymentMethod;

  /// Where it goes, as the customer picked it; empty when unknown.
  final String addressText;

  /// A private order ("order anything"): the rider buys the items.
  final bool isPrivate;

  /// A private order whose items the rider has not bought yet: the total
  /// is only the delivery so far.
  final bool purchasePending;

  /// The photo of the receipt the rider bought it with.
  final String? receiptUrl;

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
    paymentMethod: paymentMethod,
    addressText: addressText,
    isPrivate: isPrivate,
    purchasePending: purchasePending,
    receiptUrl: receiptUrl,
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
    paymentMethod: paymentMethod,
    addressText: addressText,
    isPrivate: isPrivate,
    purchasePending: purchasePending,
    receiptUrl: receiptUrl,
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
    paymentMethod,
    addressText,
    isPrivate,
    purchasePending,
    receiptUrl,
  ];
}
