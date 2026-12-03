import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/shared/data/mock_catalog.dart';
import 'package:hetta/shared/data/models/product_model.dart';

/// The sizes and add-ons of the mock products, for the product page. Only
/// the catalog feature has product details; the plain product list is in
/// [MockCatalog], shared with home, search and favorites.
abstract final class MockProductDetails {
  static ProductDetailsModel? of(String productId, String languageCode) {
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    final ProductModel? product = MockCatalog.products(languageCode)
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
