import 'package:hetta/features/addresses/data/models/place_model.dart';

/// Turns a point into a street and city, and a text into places.
abstract interface class GeocodingDataSource {
  Future<PlaceModel> reverse({
    required double latitude,
    required double longitude,
    required String languageCode,
  });

  Future<List<PlaceModel>> search({
    required String query,
    required String languageCode,
  });
}
