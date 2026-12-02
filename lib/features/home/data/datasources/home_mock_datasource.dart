import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/catalog/data/datasources/mock_catalog.dart';
import 'package:hetta/features/home/data/models/home_content_model.dart';
import 'package:hetta/features/offers/data/models/offer_model.dart';
import 'package:hetta/features/catalog/data/models/product_model.dart';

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
    );
  }
}
