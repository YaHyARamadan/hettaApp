import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/models/place_model.dart';

/// Dev and test location: always in Alexandria.
final class DeviceLocationMockDataSource implements DeviceLocationDataSource {
  const DeviceLocationMockDataSource();

  @override
  Future<({double latitude, double longitude})> currentPosition() async =>
      (latitude: 31.2001, longitude: 29.9187);
}

/// Dev and test geocoder: every point is "Corniche Road, Alexandria", and
/// every search finds the same two places.
final class GeocodingMockDataSource implements GeocodingDataSource {
  const GeocodingMockDataSource();

  @override
  Future<PlaceModel> reverse({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) async {
    final bool ar = languageCode.startsWith('ar');
    return PlaceModel(
      latitude: latitude,
      longitude: longitude,
      street: ar ? 'طريق الكورنيش' : 'Corniche Road',
      city: ar ? 'الإسكندرية' : 'Alexandria',
    );
  }

  @override
  Future<List<PlaceModel>> search({
    required String query,
    required String languageCode,
  }) async {
    final bool ar = languageCode.startsWith('ar');
    final String city = ar ? 'الإسكندرية' : 'Alexandria';
    return [
      PlaceModel(
        latitude: 31.2156,
        longitude: 29.9553,
        street: ar ? 'ميدان المنشية' : 'Mansheya Square',
        city: city,
      ),
      PlaceModel(
        latitude: 31.2132,
        longitude: 29.8854,
        street: ar ? 'قلعة قايتباي' : 'Qaitbay Citadel',
        city: city,
      ),
    ];
  }
}
