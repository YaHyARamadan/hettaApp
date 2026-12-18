import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchService {
  static const int _maxRecentSearches = 6;

  Future<List<String>> getPopularSearches({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('search_terms')
            .select(SupabaseColumns.localized('term', languageCode))
            .order('sort', ascending: true);
        return [for (final row in rows) '${row['term']}'];
      });

  Future<List<Product>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) => supabaseGuard(() async {
    try {
      final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
        'search_products',
        params: {
          'q': query,
          'lang': SupabaseColumns.lang(languageCode),
          'sort_by': sort.wire,
        },
      );
      return [
        for (final row in rows)
          ProductModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ).toEntity(),
      ];
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
    }
    final String column = 'name_${SupabaseColumns.lang(languageCode)}';
    var request = AppServices.supabase
        .from('products')
        .select(SupabaseColumns.product(languageCode));
    if (query.isNotEmpty) {
      final String pattern = query
          .replaceAll('\\', '\\\\')
          .replaceAll('%', '\\%')
          .replaceAll('_', '\\_');
      request = request.ilike(column, '%$pattern%');
    }
    final rows = await request.order('sort', ascending: true).limit(40);
    return [for (final row in rows) ProductModel.fromJson(row).toEntity()];
  });

  List<String> getRecentSearches() => AppServices.storage.getRecentSearches();

  Future<List<String>> saveRecentSearch(String query) async {
    if (query.isEmpty) return getRecentSearches();
    final List<String> updated = [
      query,
      for (final String recent in getRecentSearches())
        if (recent.toLowerCase() != query.toLowerCase()) recent,
    ].take(_maxRecentSearches).toList();
    await AppServices.storage.setRecentSearches(updated);
    return updated;
  }

  Future<void> clearRecentSearches() =>
      AppServices.storage.removeRecentSearches();
}
