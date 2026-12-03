import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/features/addresses/domain/repositories/location_repository.dart';

class GetCurrentPointUseCase {
  const GetCurrentPointUseCase(this._repository);

  final LocationRepository _repository;

  Future<Either<Failure, GeoPoint>> call() => _repository.currentPoint();
}

class GetPlaceAtUseCase {
  const GetPlaceAtUseCase(this._repository);

  final LocationRepository _repository;

  Future<Either<Failure, Place>> call(
    GeoPoint point, {
    required String languageCode,
  }) => _repository.placeAt(point, languageCode: languageCode);
}

class SearchPlacesUseCase {
  const SearchPlacesUseCase(this._repository);

  final LocationRepository _repository;

  Future<Either<Failure, List<Place>>> call(
    String query, {
    required String languageCode,
  }) => _repository.search(query, languageCode: languageCode);
}
