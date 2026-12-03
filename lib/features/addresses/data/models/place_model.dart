import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';

/// A place as the geocoder returns it (OpenStreetMap Nominatim, jsonv2).
final class PlaceModel {
  const PlaceModel({
    required this.latitude,
    required this.longitude,
    required this.street,
    required this.city,
  });

  /// Reads one Nominatim result: `lat`/`lon` as text, and an `address` map.
  factory PlaceModel.fromNominatim(Map<String, dynamic> json) {
    final double? lat = double.tryParse('${json['lat']}');
    final double? lon = double.tryParse('${json['lon']}');
    if (lat == null || lon == null) {
      throw const FormatException('Place has no coordinates.');
    }
    final Map<String, dynamic> address = json['address'] is Map
        ? Map<String, dynamic>.from(json['address'] as Map)
        : const {};
    String pick(List<String> keys) {
      for (final String key in keys) {
        final Object? value = address[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return '';
    }

    final String road = pick([
      'road',
      'pedestrian',
      'footway',
      'neighbourhood',
    ]);
    final String number = pick(['house_number']);
    final String display = '${json['display_name'] ?? ''}'.split(',').first;
    final String street = road.isEmpty
        ? display.trim()
        : (number.isEmpty ? road : '$number $road');
    final String suburb = pick(['suburb', 'quarter']);
    final String city = pick(['city', 'town', 'village', 'state', 'county']);
    return PlaceModel(
      latitude: lat,
      longitude: lon,
      street: suburb.isEmpty || suburb == street ? street : '$street, $suburb',
      city: city,
    );
  }

  final double latitude;
  final double longitude;
  final String street;
  final String city;

  Place toEntity() =>
      Place(point: GeoPoint(latitude, longitude), street: street, city: city);
}
