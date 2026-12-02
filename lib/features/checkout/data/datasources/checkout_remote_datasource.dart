import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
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

final class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  const CheckoutRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<String> placeOrder(PlaceOrderRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.orders,
      data: {
        'items': [
          for (final item in _itemsJson(request.items))
            {
              'productId': item['product_id'],
              'sizeId': item['size_id'],
              'addOnIds': item['addon_ids'],
              'quantity': item['quantity'],
            },
        ],
        'addressId': request.addressId,
        'paymentMethodId': request.paymentMethodId,
        'promoCode': request.promoCode,
      },
    );
    final Object? orderId = response.data?['orderId'];
    if (orderId == null) {
      throw const FormatException('Place order response has no orderId.');
    }
    return '$orderId';
  }
}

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
        return '$orderId';
      });
}

/// Dev-only: accepts every order.
final class CheckoutMockDataSource implements CheckoutRemoteDataSource {
  const CheckoutMockDataSource();

  @override
  Future<String> placeOrder(PlaceOrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return '12345';
  }
}
