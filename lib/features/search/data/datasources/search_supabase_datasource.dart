import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SearchSupabaseDataSource implements SearchRemoteDataSource {
  const SearchSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<String>> getPopularSearches({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('search_terms')
            .select(SupabaseColumns.localized('term', languageCode))
            .order('sort', ascending: true);
        return [for (final row in rows) '${row['term']}'];
      });

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) => supabaseGuard(() async {
    try {
      final List<dynamic> rows = await _client.rpc<List<dynamic>>(
        'search_products',
        params: {
          'q': query,
          'lang': SupabaseColumns.lang(languageCode),
          'sort_by': sort.wire,
        },
      );
      return [
        for (final row in rows)
          ProductModel.fromJson(Map<String, dynamic>.from(row as Map)),
      ];
    } on PostgrestException catch (error) {
      // PGRST202: no smart search on this database yet (migration 0024).
      if (error.code != 'PGRST202') rethrow;
    }
    final String column = 'name_${SupabaseColumns.lang(languageCode)}';
    var request = _client
        .from('products')
        .select(SupabaseColumns.product(languageCode));
    if (query.isNotEmpty) {
      // Escapes the LIKE wildcards so a typed "%" or "_" matches literally.
      final String pattern = query
          .replaceAll('\\', '\\\\')
          .replaceAll('%', '\\%')
          .replaceAll('_', '\\_');
      request = request.ilike(column, '%$pattern%');
    }
    final rows = await request.order('sort', ascending: true).limit(40);
    return rows.map(ProductModel.fromJson).toList();
  });
}
