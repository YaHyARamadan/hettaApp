import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/features/catalog/domain/entities/product_store.dart';
import 'package:hetta/shared/data/models/product_model.dart';

void main() {
  const ProductModel burger = ProductModel(
    id: 'burger',
    name: 'Burger',
    priceInPiasters: 12000,
    imageUrl: '',
  );

  test("a restaurant's product knows where it comes from", () {
    const ProductDetailsModel model = ProductDetailsModel(
      product: burger,
      store: {'id': 'grill', 'name': 'Hetta Grill', 'logo_url': 'logo.png'},
    );
    expect(
      model.toEntity().store,
      const ProductStore(id: 'grill', name: 'Hetta Grill', logoUrl: 'logo.png'),
    );
  });

  test("Hetta's own product has no store", () {
    expect(const ProductDetailsModel(product: burger).toEntity().store, isNull);
  });
}
