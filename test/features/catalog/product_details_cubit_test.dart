import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_mock_datasource.dart';
import 'package:hetta/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';

ProductDetailsCubit _cubit() => ProductDetailsCubit(
  GetProductDetailsUseCase(
    const CatalogRepositoryImpl(CatalogMockDataSource(delay: Duration.zero)),
  ),
);

void main() {
  test('load preselects the first size with quantity 1', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);

    await cubit.load(productId: 'classic-burger', languageCode: 'en');

    final state = cubit.state as ProductDetailsLoaded;
    expect(state.selectedSize?.id, 'burger-regular');
    expect(state.quantity, 1);
    expect(state.totalInPiasters, 12000);
  });

  test('size, add-ons and quantity change the total', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load(productId: 'classic-burger', languageCode: 'en');

    cubit
      ..selectSize('burger-large')
      ..toggleAddOn('burger-cheese')
      ..increment();

    final state = cubit.state as ProductDetailsLoaded;
    expect(state.unitPriceInPiasters, 12000 + 2000 + 1500);
    expect(state.totalInPiasters, (12000 + 2000 + 1500) * 2);
  });

  test('toggling an add-on twice removes it', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load(productId: 'classic-burger', languageCode: 'en');

    cubit
      ..toggleAddOn('burger-fries')
      ..toggleAddOn('burger-fries');

    expect((cubit.state as ProductDetailsLoaded).selectedAddOns, isEmpty);
  });

  test('quantity never drops below 1', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load(productId: 'classic-burger', languageCode: 'en');

    cubit.decrement();

    expect((cubit.state as ProductDetailsLoaded).quantity, 1);
  });

  test('an unknown product shows the error state', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);

    await cubit.load(productId: 'missing', languageCode: 'en');

    expect(cubit.state, isA<ProductDetailsError>());
  });
}
