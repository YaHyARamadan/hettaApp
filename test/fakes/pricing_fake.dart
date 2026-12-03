import 'package:hetta/features/cart/data/datasources/pricing_remote_datasource.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';

/// Test rules: EGP 20 delivery, free from EGP 300, 30 minutes, not a member.
final class PricingFakeDataSource implements PricingRemoteDataSource {
  const PricingFakeDataSource();

  @override
  Future<Pricing> getPricing() async => const Pricing(
    deliveryFeeInPiasters: 2000,
    freeDeliveryFromInPiasters: 30000,
    etaMinutes: 30,
    isMember: false,
  );
}
