import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/search/domain/repositories/search_repository.dart';

class SearchProductsUseCase {
  const SearchProductsUseCase(this._repository);

  final SearchRepository _repository;

  Future<Either<Failure, List<Product>>> call({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) => _repository.searchProducts(
    query: query.trim(),
    languageCode: languageCode,
    sort: sort,
  );
}
