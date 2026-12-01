import 'package:hetta/features/search/domain/repositories/search_repository.dart';

/// Reads, records and clears the user's recent searches.
class RecentSearchesUseCase {
  const RecentSearchesUseCase(this._repository);

  final SearchRepository _repository;

  List<String> get() => _repository.getRecentSearches();

  Future<List<String>> save(String query) =>
      _repository.saveRecentSearch(query.trim());

  Future<void> clear() => _repository.clearRecentSearches();
}
