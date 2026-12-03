import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

final class CatalogSupabaseDataSource implements CatalogRemoteDataSource {
  const CatalogSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<CategoryModel>> getCategories({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('categories')
            .select(
              'id,${SupabaseColumns.localized('name', languageCode)},image_url',
            )
            .order('sort', ascending: true);
        return rows.map(CategoryModel.fromJson).toList();
      });

  @override
  Future<List<ProductModel>> getProducts({
    required String categoryId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final rows = await _client
        .from('products')
        .select(SupabaseColumns.product(languageCode))
        .eq(
          categoryId.startsWith('store:') ? 'store_id' : 'category_id',
          categoryId.startsWith('store:')
              ? categoryId.substring(6)
              : categoryId,
        )
        .order('sort', ascending: true);
    return rows.map(ProductModel.fromJson).toList();
  });

  @override
  Future<ProductDetailsModel> getProductDetails({
    required String productId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final Map<String, dynamic>? row = await _client
        .from('products')
        .select(
          '${SupabaseColumns.product(languageCode)},'
          'product_options(id,kind,sort,'
          '${SupabaseColumns.localized('name', languageCode)},'
          'price_delta_piasters)',
        )
        .eq('id', productId)
        .maybeSingle();
    if (row == null) {
      throw ServerException('Product $productId not found.', code: 404);
    }
    final List<Map<String, dynamic>> options =
        [
          for (final Object? option in row['product_options'] as List? ?? [])
            if (option is Map) Map<String, dynamic>.from(option),
        ]..sort(
          (a, b) => (a['sort'] as int? ?? 0).compareTo(b['sort'] as int? ?? 0),
        );

    List<ProductOptionModel> ofKind(String kind) => [
      for (final option in options)
        if (option['kind'] == kind) ProductOptionModel.fromJson(option),
    ];
    return ProductDetailsModel(
      product: ProductModel.fromJson(row),
      sizes: ofKind('size'),
      addOns: ofKind('addon'),
    );
  });
}
