import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/models/place_model.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/features/addresses/domain/repositories/location_repository.dart';

final class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(this._device, this._geocoder);

  final DeviceLocationDataSource _device;
  final GeocodingDataSource _geocoder;

  @override
  Future<Either<Failure, GeoPoint>> currentPoint() => guardRequest(() async {
    final position = await _device.currentPosition();
    return GeoPoint(position.latitude, position.longitude);
  });

  @override
  Future<Either<Failure, Place>> placeAt(
    GeoPoint point, {
    required String languageCode,
  }) => guardRequest(() async {
    final PlaceModel model = await _geocoder.reverse(
      latitude: point.latitude,
      longitude: point.longitude,
      languageCode: languageCode,
    );
    // The map pin, not the geocoder's snapped point, is what the user chose.
    return Place(point: point, street: model.street, city: model.city);
  });

  @override
  Future<Either<Failure, List<Place>>> search(
    String query, {
    required String languageCode,
  }) => guardRequest(() async {
    final List<PlaceModel> models = await _geocoder.search(
      query: query,
      languageCode: languageCode,
    );
    return [for (final PlaceModel model in models) model.toEntity()];
  });
}
