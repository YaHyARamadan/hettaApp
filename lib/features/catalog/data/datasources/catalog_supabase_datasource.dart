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

  static const int _ownProductsLimit = 300;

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
    final bool ofStore = categoryId.startsWith('store:');
    var query = _client
        .from('products')
        .select(SupabaseColumns.product(languageCode));
    // A category lists Hetta's own products; a restaurant's products show
    // on its page (`store:<id>`) only.
    query = ofStore
        ? query.eq('store_id', categoryId.substring(6))
        : query.eq('category_id', categoryId).isFilter('store_id', null);
    final rows = await query.order('sort', ascending: true);
    return rows.map(ProductModel.fromJson).toList();
  });

  @override
  Future<List<ProductModel>> getOwnProducts({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('products')
            .select(SupabaseColumns.product(languageCode))
            .isFilter('store_id', null)
            .order('sort', ascending: true)
            .limit(_ownProductsLimit);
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
          'price_delta_piasters),'
          'store:partner_places(id,'
          '${SupabaseColumns.localized('name', languageCode)},logo_url)',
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
    final Object? store = row['store'];
    return ProductDetailsModel(
      product: ProductModel.fromJson(row),
      sizes: ofKind('size'),
      addOns: ofKind('addon'),
      store: store is Map ? Map<String, dynamic>.from(store) : null,
    );
  });
}
