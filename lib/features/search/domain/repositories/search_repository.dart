import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/product.dart';

abstract interface class SearchRepository {
  /// The popular search terms, localized by the server.
  Future<Either<Failure, List<String>>> getPopularSearches({
    required String languageCode,
  });

  /// Products matching [query] in either language, forgiving typos and
  /// Arabic spelling variants, best match first unless [sort] says
  /// otherwise. An empty query returns suggested products.
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  });

  /// The user's recent queries, newest first. Stored on the device.
  List<String> getRecentSearches();

  /// Moves [query] to the top of the recent searches and returns the list.
  Future<List<String>> saveRecentSearch(String query);

  Future<void> clearRecentSearches();
}
