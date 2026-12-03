import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// API contract: GET /promo-codes/{code} → {percentOff}; 404 when invalid.
abstract interface class PromoRemoteDataSource {
  /// The discount percentage for [code]. Throws when the code isn't valid.
  Future<int> percentOff(String code);
}

final class PromoSupabaseDataSource implements PromoRemoteDataSource {
  const PromoSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<int> percentOff(String code) => supabaseGuard(() async {
    final Object? percent = await _client.rpc(
      'promo_percent',
      params: {'code': code},
    );
    if (percent is! int) {
      throw const ServerException('Invalid promo code.', code: 404);
    }
    return percent;
  });
}
