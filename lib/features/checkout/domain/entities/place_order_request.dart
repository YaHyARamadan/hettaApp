import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// What the user is ordering, where to and how they pay. The server prices
/// it from the catalog.
final class PlaceOrderRequest extends Equatable {
  const PlaceOrderRequest({
    required this.items,
    required this.addressId,
    required this.paymentMethodId,
    this.promoCode,
    this.pickup,
  });

  final List<CartItem> items;
  final String addressId;
  final String paymentMethodId;
  final String? promoCode;

  /// A place to buy the order from, when the customer chose one.
  final PickupPoint? pickup;

  @override
  List<Object?> get props => [
    items,
    addressId,
    paymentMethodId,
    promoCode,
    pickup,
  ];
}
