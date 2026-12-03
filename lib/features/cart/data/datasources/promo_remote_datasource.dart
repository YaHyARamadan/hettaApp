import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// API contract: GET /promo-codes/{code} → {percentOff}; 404 when invalid.
abstract interface class PromoRemoteDataSource {
  /// The discount percentage for [code]. Throws when the code isn't valid.
  Future<int> percentOff(String code);
}

/// Dev-only: HETTA10 gives 10% off, like the Supabase seed.
final class PromoMockDataSource implements PromoRemoteDataSource {
  const PromoMockDataSource();

  @override
  Future<int> percentOff(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (code == 'HETTA10') return 10;
    throw const ServerException('Invalid promo code.', code: 404);
  }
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
