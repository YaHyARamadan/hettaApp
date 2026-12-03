import 'fake_catalog.dart';

import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/favorites/data/datasources/favorites_remote_datasource.dart';

/// Dev-only favorites, kept in memory.
final class FavoritesMockDataSource implements FavoritesRemoteDataSource {
  FavoritesMockDataSource({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  // Newest first, seeded like the design.
  final List<String> _ids = [
    'classic-burger',
    'margherita-pizza',
    'coca-cola',
    'french-fries',
  ];

  @override
  Future<List<ProductModel>> getFavorites({
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    final List<ProductModel> catalog = MockCatalog.products(languageCode);
    return [
      for (final String id in _ids)
        ...catalog.where((ProductModel product) => product.id == id),
    ];
  }

  @override
  Future<void> addFavorite(String productId) async {
    await Future<void>.delayed(delay);
    _ids
      ..remove(productId)
      ..insert(0, productId);
  }

  @override
  Future<void> removeFavorite(String productId) async {
    await Future<void>.delayed(delay);
    _ids.remove(productId);
  }
}
