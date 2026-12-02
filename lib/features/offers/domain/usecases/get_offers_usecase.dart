import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/offers/domain/repositories/offers_repository.dart';

class GetOffersUseCase {
  const GetOffersUseCase(this._repository);

  final OffersRepository _repository;

  Future<Either<Failure, List<Offer>>> call({required String languageCode}) =>
      _repository.getOffers(languageCode: languageCode);
}
