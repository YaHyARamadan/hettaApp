import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/search/domain/repositories/search_repository.dart';

class GetPopularSearchesUseCase {
  const GetPopularSearchesUseCase(this._repository);

  final SearchRepository _repository;

  Future<Either<Failure, List<String>>> call({required String languageCode}) =>
      _repository.getPopularSearches(languageCode: languageCode);
}
