import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/places/data/datasources/places_remote_datasource.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/repositories/places_repository.dart';

final class PlacesRepositoryImpl implements PlacesRepository {
  const PlacesRepositoryImpl(this._source);

  final PlacesRemoteDataSource _source;

  @override
  Future<Either<Failure, List<PartnerPlace>>> list({String? categoryId}) =>
      guardRequest(() => _source.list(categoryId: categoryId));

  @override
  Future<Either<Failure, Unit>> save(PartnerPlace place) =>
      guardRequest(() async {
        await _source.save(place);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> delete(String placeId) =>
      guardRequest(() async {
        await _source.delete(placeId);
        return unit;
      });
}
