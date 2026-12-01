import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';

class GetHomeUseCase {
  const GetHomeUseCase(this._repository);

  final HomeRepository _repository;

  Future<Either<Failure, HomeContent>> call({required String languageCode}) =>
      _repository.getHome(languageCode: languageCode);
}
