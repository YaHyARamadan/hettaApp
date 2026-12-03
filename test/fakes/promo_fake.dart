import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/cart/data/datasources/promo_remote_datasource.dart';
import 'package:hetta/features/cart/domain/entities/promo.dart';

/// HETTA10 gives 10% off the items, FREEDEL 100% off delivery.
final class PromoMockDataSource implements PromoRemoteDataSource {
  const PromoMockDataSource();

  @override
  Future<Promo> lookup(String code) async {
    if (code == 'HETTA10') return const Promo(percent: 10);
    if (code == 'FREEDEL') return const Promo(percent: 100, onDelivery: true);
    throw const ServerException('Invalid promo code.', code: 404);
  }
}
