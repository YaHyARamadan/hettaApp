import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/repositories/places_repository.dart';

class GetPlacesUseCase {
  const GetPlacesUseCase(this._repository);

  final PlacesRepository _repository;

  Future<Either<Failure, List<PartnerPlace>>> call({String? categoryId}) =>
      _repository.list(categoryId: categoryId);
}

/// Checks the place has names and a point on the map, then saves it.
class SavePlaceUseCase {
  const SavePlaceUseCase(this._repository);

  final PlacesRepository _repository;

  Future<Either<Failure, Unit>> call(PartnerPlace place) {
    if (place.nameEn.trim().isEmpty ||
        place.nameAr.trim().isEmpty ||
        (place.point.latitude == 0 && place.point.longitude == 0)) {
      return Future.value(
        const Left(ValidationFailure('Names and a map point are required.')),
      );
    }
    return _repository.save(place);
  }
}

class DeletePlaceUseCase {
  const DeletePlaceUseCase(this._repository);

  final PlacesRepository _repository;

  Future<Either<Failure, Unit>> call(String placeId) =>
      _repository.delete(placeId);
}

class GetPlaceUseCase {
  const GetPlaceUseCase(this._repository);

  final PlacesRepository _repository;

  Future<Either<Failure, PartnerPlace>> call(String id) => _repository.byId(id);
}
