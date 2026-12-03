import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class PromoRemoteDataSource {
  /// The code's discount. Throws when the code isn't valid.
  Future<Promo> lookup(String code);
}

final class PromoSupabaseDataSource implements PromoRemoteDataSource {
  const PromoSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<Promo> lookup(String code) => supabaseGuard(() async {
    final Object? info = await _client.rpc<Object?>(
      'promo_info',
      params: {'code': code},
    );
    if (info is! Map) {
      throw const ServerException('Invalid promo code.', code: 404);
    }
    return Promo(
      percent: int.tryParse('${info['percent']}') ?? 0,
      onDelivery: info['kind'] == 'delivery',
      storeId: info['store_id']?.toString(),
    );
  });
}
