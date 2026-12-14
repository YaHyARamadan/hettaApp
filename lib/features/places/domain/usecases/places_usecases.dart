import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/repositories/places_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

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

  /// The most pictures a place keeps per list, and amenities it shows (the
  /// database's limits, migration 0027).
  static const int maxPictures = 30;
  static const int maxAmenities = 12;

  static final RegExp _hhmm = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  Future<Either<Failure, Unit>> call(PartnerPlace place) {
    if (!isValid(place)) {
      return Future.value(
        const Left(ValidationFailure('Check the names, map point and page.')),
      );
    }
    return _repository.save(place);
  }

  /// Names and a map point are needed; the page's numbers must be in range
  /// and each hour, when given, `HH:mm`.
  static bool isValid(PartnerPlace place) {
    final double? rating = place.rating;
    final int? discount = place.discountPercent;
    final int? forTwo = place.priceForTwoPiasters;
    bool time(String value) => value.isEmpty || _hhmm.hasMatch(value);
    return place.nameEn.trim().isNotEmpty &&
        place.nameAr.trim().isNotEmpty &&
        place.hasPoint &&
        (rating == null || (rating >= 0 && rating <= 5)) &&
        (discount == null || (discount >= 1 && discount <= 90)) &&
        (forTwo == null || (forTwo >= 0 && forTwo <= 10000000)) &&
        time(place.opensAt) &&
        time(place.closesAt) &&
        place.menuImages.length <= maxPictures &&
        place.galleryImages.length <= maxPictures &&
        place.amenities.length <= maxAmenities;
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

/// The open places nearest to [from], closest first, within [maxKm]. With
/// no point it lists the best rated ones, without distances.
class GetNearbyPlacesUseCase {
  const GetNearbyPlacesUseCase(this._repository);

  final PlacesRepository _repository;

  static const int limit = 10;
  static const double maxKm = 30;

  Future<Either<Failure, List<NearbyPlace>>> call({GeoPoint? from}) async {
    final result = await _repository.list();
    return result.map((places) => nearest(places, from));
  }

  static List<NearbyPlace> nearest(List<PartnerPlace> places, GeoPoint? from) {
    final List<NearbyPlace> found = [
      for (final PartnerPlace place in places)
        if (place.active)
          NearbyPlace(
            place: place,
            distanceKm: from == null || !place.hasPoint
                ? null
                : from.distanceKmTo(place.point),
          ),
    ];
    if (from != null) {
      found.removeWhere((p) => p.distanceKm == null || p.distanceKm! > maxKm);
      found.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    } else {
      found.sort(
        (a, b) => (b.place.rating ?? -1).compareTo(a.place.rating ?? -1),
      );
    }
    return found.take(limit).toList();
  }
}
