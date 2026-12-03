import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Places an order and returns its id.
///
/// API contract: POST /orders with {items, addressId, paymentMethodId,
/// promoCode} → {orderId}, where each item is
/// {productId, sizeId, addOnIds, quantity}.
abstract interface class CheckoutRemoteDataSource {
  Future<String> placeOrder(PlaceOrderRequest request);
}

List<Map<String, dynamic>> _itemsJson(List<CartItem> items) => [
  for (final CartItem item in items)
    {
      'product_id': item.product.id,
      'size_id': item.size?.id,
      'addon_ids': [for (final addOn in item.addOns) addOn.id],
      'quantity': item.quantity,
    },
];

/// Calls the place_order function, which prices the order on the server.
final class CheckoutSupabaseDataSource implements CheckoutRemoteDataSource {
  const CheckoutSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<String> placeOrder(PlaceOrderRequest request) =>
      supabaseGuard(() async {
        final Object? orderId = await _client.rpc<Object?>(
          'place_order',
          params: {
            'items': _itemsJson(request.items),
            'address_id': request.addressId,
            'payment_method_id': request.paymentMethodId,
            'promo_code': request.promoCode,
          },
        );
        if (request.pickup case final pickup?) {
          await _client.rpc<void>(
            'set_order_pickup',
            params: {
              'order_id': int.tryParse('$orderId') ?? -1,
              'lat': pickup.point.latitude,
              'lng': pickup.point.longitude,
              'label': pickup.label,
            },
          );
        }
        return '$orderId';
      });
}
