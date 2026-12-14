import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';

/// Dev-only data source. Replace it with SearchRemoteDataSourceImpl when the
/// backend is available.
final class SearchMockDataSource implements SearchRemoteDataSource {
  const SearchMockDataSource();

  @override
  Future<List<String>> getPopularSearches({
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _isArabic(languageCode)
        ? const ['فراخ', 'بقالة', 'مشروبات', 'سناكس', 'فاكهة', 'مستلزمات']
        : const [
            'Chicken',
            'Groceries',
            'Drinks',
            'Snacks',
            'Fruits',
            'Essentials',
          ];
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final bool isArabic = _isArabic(languageCode);
    final List<ProductModel> products = [
      ProductModel(
        id: 'burger',
        name: isArabic ? 'برجر كلاسيك' : 'Classic Burger',
        priceInPiasters: 12000,
        imageUrl: 'assets/images/products/burger.png',
      ),
      ProductModel(
        id: 'pizza',
        name: isArabic ? 'بيتزا مارجريتا' : 'Margherita Pizza',
        priceInPiasters: 15000,
        imageUrl: 'assets/images/home/offer_pizza.png',
      ),
      ProductModel(
        id: 'cola',
        name: isArabic ? 'كوكا كولا' : 'Coca Cola',
        priceInPiasters: 1500,
        imageUrl: '',
      ),
      ProductModel(
        id: 'fries',
        name: isArabic ? 'بطاطس' : 'French Fries',
        priceInPiasters: 2500,
        imageUrl: '',
      ),
    ];
    final String normalized = query.toLowerCase();
    if (normalized.isEmpty) return products;
    return [
      for (final ProductModel product in products)
        if (product.name.toLowerCase().contains(normalized)) product,
    ];
  }

  static bool _isArabic(String languageCode) =>
      languageCode.toLowerCase().startsWith('ar');
}
