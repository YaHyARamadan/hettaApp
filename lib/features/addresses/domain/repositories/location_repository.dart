import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';

/// The device location and place lookup behind the address map.
abstract interface class LocationRepository {
  /// Where the device is now. Fails with a [LocationFailure] when location is
  /// off or not allowed.
  Future<Either<Failure, GeoPoint>> currentPoint();

  /// The street and city at [point].
  Future<Either<Failure, Place>> placeAt(
    GeoPoint point, {
    required String languageCode,
  });

  /// Places matching [query], best first.
  Future<Either<Failure, List<Place>>> search(
    String query, {
    required String languageCode,
  });
}
