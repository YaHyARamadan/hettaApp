import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/product.dart';

class FavoritesService {
  Future<List<Product>> getFavorites({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('favorites')
            .select('products(${SupabaseColumns.product(languageCode)})')
            .order('created_at', ascending: false);
        return [
          for (final row in rows)
            if (row['products'] is Map)
              ProductModel.fromJson(
                Map<String, dynamic>.from(row['products'] as Map),
              ).toEntity(),
        ];
      });

  Future<void> addFavorite(String productId) => supabaseGuard(
    () =>
        AppServices.supabase.from('favorites').upsert({'product_id': productId}),
  );

  Future<void> removeFavorite(String productId) => supabaseGuard(
    () => AppServices.supabase
        .from('favorites')
        .delete()
        .eq('product_id', productId),
  );
}
