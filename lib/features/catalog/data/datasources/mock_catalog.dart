import 'package:hetta/features/catalog/data/models/category_model.dart';
import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/features/catalog/data/models/product_model.dart';

/// Dev-only catalog shared by every mock data source. It mirrors the seed
/// data in supabase/migrations/0001_init.sql, so both modes show the same
/// products. Remove it with the mock data sources before release.
abstract final class MockCatalog {
  static bool _ar(String languageCode) =>
      languageCode.toLowerCase().startsWith('ar');

  static List<CategoryModel> categories(String languageCode) {
    final bool ar = _ar(languageCode);
    return [
      CategoryModel(
        id: 'food',
        name: ar ? 'أكل' : 'Food',
        imageUrl: 'assets/images/products/burger.png',
      ),
      CategoryModel(
        id: 'groceries',
        name: ar ? 'بقالة' : 'Groceries',
        imageUrl: 'assets/images/products/eggs.png',
      ),
      CategoryModel(
        id: 'drinks',
        name: ar ? 'مشروبات' : 'Drinks',
        imageUrl: 'assets/images/products/cola.png',
      ),
      CategoryModel(
        id: 'essentials',
        name: ar ? 'مستلزمات' : 'Essentials',
        imageUrl: 'assets/images/products/milk.png',
      ),
    ];
  }

  static List<ProductModel> products(String languageCode) {
    final bool ar = _ar(languageCode);
    return [
      ProductModel(
        id: 'classic-burger',
        categoryId: 'food',
        name: ar ? 'برجر كلاسيك' : 'Classic Burger',
        description: ar
            ? 'لحم بقري، خس فريش، جبنة وصوص مخصوص.'
            : 'Juicy beef, fresh lettuce, cheese and special sauce.',
        priceInPiasters: 12000,
        originalPriceInPiasters: 15000,
        rating: 4.8,
        imageUrl: 'assets/images/products/burger.png',
      ),
      ProductModel(
        id: 'margherita-pizza',
        categoryId: 'food',
        name: ar ? 'بيتزا مارجريتا' : 'Margherita Pizza',
        description: ar
            ? 'موتزاريلا فريش وصلصة طماطم.'
            : 'Fresh mozzarella and tomato sauce.',
        priceInPiasters: 15000,
        rating: 4.7,
        imageUrl: 'assets/images/home/offer_pizza.png',
      ),
      ProductModel(
        id: 'fried-chicken-bucket',
        categoryId: 'food',
        name: ar ? 'باكت فراخ مقلية' : 'Fried Chicken Bucket',
        description: ar ? 'مقرمشة وطعمها حلو.' : 'Crispy and tasty.',
        priceInPiasters: 18000,
        rating: 4.6,
        imageUrl: '',
      ),
      ProductModel(
        id: 'chicken-sandwich',
        categoryId: 'food',
        name: ar ? 'ساندوتش فراخ' : 'Chicken Sandwich',
        description: ar
            ? 'فراخ مشوية وصوص مخصوص.'
            : 'Grilled chicken, special sauce.',
        priceInPiasters: 11000,
        rating: 4.5,
        imageUrl: '',
      ),
      ProductModel(
        id: 'french-fries',
        categoryId: 'food',
        name: ar ? 'بطاطس' : 'French Fries',
        description: ar ? 'بطاطس دهبي مقرمش.' : 'Crispy golden fries.',
        priceInPiasters: 2500,
        rating: 4.4,
        imageUrl: 'assets/images/products/chips.png',
      ),
      ProductModel(
        id: 'coca-cola',
        categoryId: 'drinks',
        name: ar ? 'كوكا كولا' : 'Coca Cola',
        description: ar ? 'كانز ساقع.' : 'Ice-cold can.',
        priceInPiasters: 1500,
        imageUrl: 'assets/images/products/cola.png',
      ),
      ProductModel(
        id: 'milk',
        categoryId: 'groceries',
        name: ar ? 'لبن' : 'Milk',
        description: ar ? 'لبن كامل الدسم.' : 'Fresh full-cream milk.',
        priceInPiasters: 2500,
        imageUrl: 'assets/images/products/milk.png',
      ),
      ProductModel(
        id: 'eggs',
        categoryId: 'groceries',
        name: ar ? 'بيض' : 'Eggs',
        description: ar ? 'كرتونة 30 بيضة.' : 'A tray of 30 eggs.',
        priceInPiasters: 6000,
        imageUrl: 'assets/images/products/eggs.png',
      ),
    ];
  }

  /// The ids shown in "Popular now" on home.
  static const List<String> popularIds = [
    'classic-burger',
    'margherita-pizza',
    'french-fries',
    'coca-cola',
  ];

  static ProductDetailsModel? details(String productId, String languageCode) {
    final bool ar = _ar(languageCode);
    final ProductModel? product = products(languageCode)
        .where((ProductModel p) => p.id == productId)
        .firstOrNull;
    if (product == null) return null;
    if (productId != 'classic-burger') {
      return ProductDetailsModel(product: product);
    }
    return ProductDetailsModel(
      product: product,
      sizes: [
        ProductOptionModel(
          id: 'burger-regular',
          name: ar ? 'عادي' : 'Regular',
          priceDeltaInPiasters: 0,
        ),
        ProductOptionModel(
          id: 'burger-large',
          name: ar ? 'كبير' : 'Large',
          priceDeltaInPiasters: 2000,
        ),
        ProductOptionModel(
          id: 'burger-xlarge',
          name: ar ? 'كبير جداً' : 'X-Large',
          priceDeltaInPiasters: 3000,
        ),
      ],
      addOns: [
        ProductOptionModel(
          id: 'burger-fries',
          name: ar ? 'بطاطس' : 'Fries',
          priceDeltaInPiasters: 2500,
        ),
        ProductOptionModel(
          id: 'burger-drink',
          name: ar ? 'مشروب' : 'Drink',
          priceDeltaInPiasters: 2000,
        ),
        ProductOptionModel(
          id: 'burger-cheese',
          name: ar ? 'جبنة زيادة' : 'Extra Cheese',
          priceDeltaInPiasters: 1500,
        ),
      ],
    );
  }
}
