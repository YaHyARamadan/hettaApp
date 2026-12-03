import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/cart/data/datasources/promo_remote_datasource.dart';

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
