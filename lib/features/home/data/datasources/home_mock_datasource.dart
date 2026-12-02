import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/catalog/data/models/category_model.dart';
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
      categories: [
        CategoryModel(
          id: 'food',
          name: isArabic ? 'أكل' : 'Food',
          imageUrl: '',
        ),
        CategoryModel(
          id: 'groceries',
          name: isArabic ? 'بقالة' : 'Groceries',
          imageUrl: '',
        ),
        CategoryModel(
          id: 'drinks',
          name: isArabic ? 'مشروبات' : 'Drinks',
          imageUrl: '',
        ),
        CategoryModel(
          id: 'essentials',
          name: isArabic ? 'مستلزمات' : 'Essentials',
          imageUrl: '',
        ),
      ],
      offers: [
        OfferModel(
          id: 'special-offer',
          title: isArabic ? 'عروض خاصة' : 'Special Offers',
          subtitle: isArabic ? 'ماتفوتش الفرصة!' : "Don't miss out!",
          imageUrl: 'assets/images/home/offer_pizza.png',
        ),
      ],
      popularProducts: [
        ProductModel(
          id: 'cola',
          name: isArabic ? 'كوكا كولا' : 'Coca Cola',
          priceInPiasters: 2000,
          imageUrl: '',
        ),
        ProductModel(
          id: 'chips',
          name: isArabic ? 'لايز' : "Lay's Chips",
          priceInPiasters: 1500,
          imageUrl: '',
        ),
        ProductModel(
          id: 'milk',
          name: isArabic ? 'لبن' : 'Milk',
          priceInPiasters: 2500,
          imageUrl: '',
        ),
        ProductModel(
          id: 'eggs',
          name: isArabic ? 'بيض' : 'Eggs',
          priceInPiasters: 6000,
          imageUrl: '',
        ),
      ],
    );
  }
}
