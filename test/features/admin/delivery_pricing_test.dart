import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';

void main() {
  const DeliveryPricing pricing = DeliveryPricing(
    baseInPiasters: 1000,
    perKmInPiasters: 500,
    minInPiasters: 1500,
    maxInPiasters: 6000,
    riderSharePercent: 80,
    appFeePercent: 1,
  );

  test('5 km costs base + 5 x per km', () {
    expect(pricing.feeFor(5), 3500);
    expect(pricing.customerFeeFor(5), 3500);
  });

  test('the fee stays between the minimum and the maximum', () {
    expect(pricing.feeFor(0), 1500);
    expect(pricing.feeFor(100), 6000);
  });

  test('a 20% delivery offer lowers what the customer pays only', () {
    final DeliveryPricing offer = pricing.copyWith(adjustPercent: -20);
    expect(offer.customerFeeFor(5), 2800);
    expect(offer.riderNetOf(offer.feeFor(5)), pricing.riderNetOf(3500));
  });

  test('the rider earns their share less the 1% app fee', () {
    expect(pricing.riderShareOf(3500), 2800);
    expect(pricing.appFeeOf(3500), 28);
    expect(pricing.riderNetOf(3500), 2772);
    expect(pricing.companyMarginFor(5), 3500 - 2772);
  });

  test('a share above 100% is not valid', () {
    expect(pricing.copyWith(riderSharePercent: 120).isValid, isFalse);
  });
}
