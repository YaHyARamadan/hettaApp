import 'dart:convert';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:hetta/features/cart/domain/entities/promo.dart';

class CartService {
  Future<List<CartItem>> loadCart() async {
    final String? json = AppServices.storage.getCart();
    if (json == null) return const [];
    try {
      return [
        for (final Object? item in jsonDecode(json) as List)
          if (item is Map)
            CartItem.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveCart(List<CartItem> items) => AppServices.storage.setCart(
    jsonEncode([for (final item in items) item.toJson()]),
  );

  Future<Promo> validatePromo(String code) => supabaseGuard(() async {
    final Object? info = await AppServices.supabase.rpc<Object?>(
      'promo_info',
      params: {'code': code},
    );
    if (info is! Map) {
      throw const ServerFailure('Invalid promo code.', code: 404);
    }
    return Promo(
      percent: int.tryParse('${info['percent']}') ?? 0,
      onDelivery: info['kind'] == 'delivery',
      storeId: info['store_id']?.toString(),
    );
  });

  Future<Pricing> loadPricing() => supabaseGuard(() async {
    final Map<String, dynamic> settings = await AppServices.supabase
        .from('app_settings')
        .select('delivery_fee_piasters,free_delivery_from_piasters,eta_minutes')
        .single();
    final String? userId = AppServices.supabase.auth.currentUser?.id;
    bool member = false;
    if (userId != null) {
      final Map<String, dynamic>? profile = await AppServices.supabase
          .from('profiles')
          .select('is_plus')
          .eq('id', userId)
          .maybeSingle();
      member = profile?['is_plus'] == true;
    }
    return Pricing(
      deliveryFeeInPiasters: settings['delivery_fee_piasters'] as int,
      freeDeliveryFromInPiasters:
          settings['free_delivery_from_piasters'] as int,
      etaMinutes: settings['eta_minutes'] as int,
      isMember: member,
    );
  });
}
