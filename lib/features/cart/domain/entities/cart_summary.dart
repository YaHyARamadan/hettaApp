import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:hetta/features/cart/domain/entities/promo.dart';

/// The cart's money: subtotal, delivery, discount and total. The same rules
/// run on the server in place_order, which has the final word on the price.
/// At checkout [quotedDeliveryFee] is the server's distance price, so what
/// the customer sees is what they pay.
final class CartSummary extends Equatable {
  const CartSummary({
    required this.subtotalInPiasters,
    required this.deliveryFeeInPiasters,
    required this.discountInPiasters,
  });

  factory CartSummary.of(
    List<CartItem> items, {
    required Pricing pricing,
    Promo promo = Promo.none,
    int? quotedDeliveryFee,
  }) {
    final int subtotal = items.fold(
      0,
      (int sum, CartItem item) => sum + item.totalInPiasters,
    );
    final int fee = quotedDeliveryFee != null
        ? (subtotal == 0 ? 0 : quotedDeliveryFee)
        : subtotal == 0 ||
              pricing.isMember ||
              subtotal >= pricing.freeDeliveryFromInPiasters
        ? 0
        : pricing.deliveryFeeInPiasters;
    return CartSummary(
      subtotalInPiasters: subtotal,
      deliveryFeeInPiasters: fee,
      discountInPiasters: promo.onDelivery
          ? fee * promo.percent ~/ 100
          : subtotal * promo.percent ~/ 100,
    );
  }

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
