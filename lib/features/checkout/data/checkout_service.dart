import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

List<Map<String, dynamic>> _itemsJson(List<CartItem> items) => [
  for (final CartItem item in items)
    {
      'product_id': item.product.id,
      'size_id': item.size?.id,
      'addon_ids': [for (final addOn in item.addOns) addOn.id],
      'quantity': item.quantity,
      if (item.note.isNotEmpty) 'note': item.note,
    },
];

class CheckoutService {
  Future<String> placeOrder(PlaceOrderRequest request) =>
      supabaseGuard(() async {
        if (request.useCredit) {
          try {
            final Object? orderId = await AppServices.supabase.rpc<Object?>(
              'place_order_v4',
              params: {
                'items': _itemsJson(request.items),
                'address_id': request.addressId,
                'payment_method_id': request.paymentMethodId,
                'promo_code': request.promoCode,
                'payment_reference': request.paymentReference,
                'pickup_lat': request.pickup?.point.latitude,
                'pickup_lng': request.pickup?.point.longitude,
                'pickup_label': request.pickup?.label,
                'use_credit': true,
              },
            );
            return '$orderId';
          } on PostgrestException catch (error) {
            if (error.code != 'PGRST202') rethrow;
            throw const ServerFailure('Hetta credit is not available.');
          }
        }
        for (final String function in const [
          'place_order_v3',
          'place_order_v2',
        ]) {
          try {
            final Object? orderId = await AppServices.supabase.rpc<Object?>(
              function,
              params: {
                'items': _itemsJson(request.items),
                'address_id': request.addressId,
                'payment_method_id': request.paymentMethodId,
                'promo_code': request.promoCode,
                'payment_reference': request.paymentReference,
                'pickup_lat': request.pickup?.point.latitude,
                'pickup_lng': request.pickup?.point.longitude,
                'pickup_label': request.pickup?.label,
              },
            );
            return '$orderId';
          } on PostgrestException catch (error) {
            if (error.code != 'PGRST202') rethrow;
          }
        }
        final Object? orderId = await AppServices.supabase.rpc<Object?>(
          'place_order',
          params: {
            'items': _itemsJson(request.items),
            'address_id': request.addressId,
            'payment_method_id': request.paymentMethodId,
            'promo_code': request.promoCode,
          },
        );
        if (request.pickup case final pickup?) {
          await AppServices.supabase.rpc<void>(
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

  Future<DeliveryQuote?> quoteDelivery(DeliveryQuoteRequest request) =>
      supabaseGuard(() async {
        try {
          final List<dynamic> rows = request.isPrivate
              ? await AppServices.supabase.rpc<List<dynamic>>(
                  'quote_private_delivery',
                  params: {
                    'address_id': request.addressId,
                    'pickup_lat': request.pickupLatitude,
                    'pickup_lng': request.pickupLongitude,
                  },
                )
              : await AppServices.supabase.rpc<List<dynamic>>(
                  'quote_delivery',
                  params: {
                    'address_id': request.addressId,
                    'store_id': request.storeId,
                    'pickup_lat': request.pickupLatitude,
                    'pickup_lng': request.pickupLongitude,
                    'subtotal_piasters': request.subtotalInPiasters,
                  },
                );
          if (rows.isEmpty) return null;
          final Map<String, dynamic> row = Map<String, dynamic>.from(
            rows.first as Map,
          );
          return DeliveryQuote(
            feeInPiasters: (row['fee_piasters'] as num?)?.toInt() ?? 0,
            fullFeeInPiasters: (row['full_fee_piasters'] as num?)?.toInt() ?? 0,
            distanceKm: (row['km'] as num?)?.toDouble(),
            isFree: row['is_free'] == true,
            adjustPercent: (row['adjust_percent'] as num?)?.toInt() ?? 0,
          );
        } on PostgrestException catch (error) {
          if (error.code == 'PGRST202') return null;
          rethrow;
        }
      });
}
