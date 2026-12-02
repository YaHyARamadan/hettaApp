import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/catalog/data/datasources/mock_catalog.dart';
import 'package:hetta/features/catalog/data/models/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// The signed-in user's favorite products.
///
/// API contract (the list with the `Accept-Language: ar|en` header):
/// - GET /favorites → [product], newest first.
/// - PUT /favorites/{productId} adds one; DELETE removes it.
abstract interface class FavoritesRemoteDataSource {
  Future<List<ProductModel>> getFavorites({required String languageCode});

  Future<void> addFavorite(String productId);

  Future<void> removeFavorite(String productId);
}

final class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  const FavoritesRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ProductModel>> getFavorites({
    required String languageCode,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.favorites,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Favorites response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map) ProductModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<void> addFavorite(String productId) async {
    await _apiClient.put<Object?>(ApiEndpoints.favorite(productId));
  }

  @override
  Future<void> removeFavorite(String productId) async {
    await _apiClient.delete<Object?>(ApiEndpoints.favorite(productId));
  }
}

final class FavoritesSupabaseDataSource implements FavoritesRemoteDataSource {
  const FavoritesSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ProductModel>> getFavorites({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('favorites')
            .select('products(${SupabaseColumns.product(languageCode)})')
            .order('created_at', ascending: false);
        return [
          for (final row in rows)
            if (row['products'] is Map)
              ProductModel.fromJson(
                Map<String, dynamic>.from(row['products'] as Map),
              ),
        ];
      });

  @override
  Future<void> addFavorite(String productId) => supabaseGuard(
    () => _client.from('favorites').upsert({'product_id': productId}),
  );

  @override
  Future<void> removeFavorite(String productId) => supabaseGuard(
    () => _client.from('favorites').delete().eq('product_id', productId),
  );
}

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
