import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';

import 'fake_catalog.dart';

import 'package:hetta/features/home/data/models/home_content_model.dart';
import 'package:hetta/features/home/data/models/home_voucher_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';

// Dev-only mock and asset data. Remove this datasource before release.
const bool simulateError = false;
const bool simulateEmpty = false;

/// Dev-only data source. Replace it with HomeRemoteDataSourceImpl before
/// release when the backend is available.
final class HomeMockDataSource implements HomeRemoteDataSource {
  const HomeMockDataSource();

  @override
  Future<HomeContentModel> getHome({required String languageCode}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (simulateError) throw StateError('Simulated home failure.');

    final bool isArabic = languageCode.toLowerCase().startsWith('ar');
    if (simulateEmpty) {
      return HomeContentModel(
        deliveryCity: isArabic ? 'الإسكندرية' : 'Alexandria',
        hasUnreadNotifications: true,
        categories: const [],
        offers: const [],
        popularProducts: const [],
      );
    }

    return HomeContentModel(
      deliveryCity: isArabic ? 'الإسكندرية' : 'Alexandria',
      hasUnreadNotifications: true,
      categories: MockCatalog.categories(languageCode),
      offers: [
        OfferModel(
          id: 'special-offer',
          title: isArabic ? 'عروض خاصة' : 'Special Offers',
          subtitle: isArabic ? 'ماتفوتش الفرصة!' : "Don't miss out!",
          imageUrl: 'assets/images/home/offer_pizza.png',
        ),
      ],
      popularProducts: [
        for (final ProductModel product in MockCatalog.products(languageCode))
          if (MockCatalog.popularIds.contains(product.id)) product,
      ],
      discountedProducts: [
        for (final ProductModel product in MockCatalog.products(languageCode))
          if ((product.originalPriceInPiasters ?? 0) > product.priceInPiasters)
            product,
      ],
      vouchers: const [
        HomeVoucherModel(code: 'HETTA20', percentOff: 20),
        HomeVoucherModel(code: 'FREEDEL', percentOff: 50, kind: 'delivery'),
      ],
      userPoint: const GeoPoint(31.2001, 29.9187),
    );
  }
}
