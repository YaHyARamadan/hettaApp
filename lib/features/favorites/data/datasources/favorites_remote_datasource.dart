import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/product_model.dart';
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
