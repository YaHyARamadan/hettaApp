import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';

abstract interface class PlacesRepository {
  /// Active places, of one category when [categoryId] is given. Admins also
  /// get the hidden ones.
  Future<Either<Failure, List<PartnerPlace>>> list({String? categoryId});

  Future<Either<Failure, PartnerPlace>> byId(String id);

  Future<Either<Failure, Unit>> save(PartnerPlace place);

  Future<Either<Failure, Unit>> delete(String placeId);
}
