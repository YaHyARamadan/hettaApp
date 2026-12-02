import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';

/// The cart's money: subtotal, delivery, discount and total. The same rules
/// run on the server in place_order, which has the final word on the price.
final class CartSummary extends Equatable {
  const CartSummary({
    required this.subtotalInPiasters,
    required this.deliveryFeeInPiasters,
    required this.discountInPiasters,
  });

  factory CartSummary.of(List<CartItem> items, {int promoPercent = 0}) {
    final int subtotal = items.fold(
      0,
      (int sum, CartItem item) => sum + item.totalInPiasters,
    );
    return CartSummary(
      subtotalInPiasters: subtotal,
      deliveryFeeInPiasters: subtotal == 0 || subtotal >= freeDeliveryFrom
          ? 0
          : deliveryFee,
      discountInPiasters: subtotal * promoPercent ~/ 100,
    );
  }

  /// EGP 300: orders from here deliver free.
  static const int freeDeliveryFrom = 30000;

  /// EGP 20.
  static const int deliveryFee = 2000;

  final int subtotalInPiasters;
  final int deliveryFeeInPiasters;
  final int discountInPiasters;

  int get totalInPiasters =>
      subtotalInPiasters + deliveryFeeInPiasters - discountInPiasters;

  @override
  List<Object?> get props => [
    subtotalInPiasters,
    deliveryFeeInPiasters,
    discountInPiasters,
  ];
}
