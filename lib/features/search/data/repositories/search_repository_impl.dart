import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:hetta/features/search/domain/repositories/search_repository.dart';

final class SearchRepositoryImpl implements SearchRepository {
  const SearchRepositoryImpl(this._dataSource, this._localStorage);

  static const int _maxRecentSearches = 6;

  final SearchRemoteDataSource _dataSource;
  final LocalStorage _localStorage;

  @override
  Future<Either<Failure, List<String>>> getPopularSearches({
    required String languageCode,
  }) => guardRequest(
    () => _dataSource.getPopularSearches(languageCode: languageCode),
  );

  @override
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) => guardRequest(() async {
    final models = await _dataSource.searchProducts(
      query: query,
      languageCode: languageCode,
      sort: sort,
    );
    return [for (final model in models) model.toEntity()];
  });

  @override
  List<String> getRecentSearches() => _localStorage.getRecentSearches();

  @override
  Future<List<String>> saveRecentSearch(String query) async {
    if (query.isEmpty) return getRecentSearches();
    final List<String> updated = [
      query,
      for (final String recent in getRecentSearches())
        if (recent.toLowerCase() != query.toLowerCase()) recent,
    ].take(_maxRecentSearches).toList();
    await _localStorage.setRecentSearches(updated);
    return updated;
  }

  @override
  Future<void> clearRecentSearches() => _localStorage.removeRecentSearches();
}
