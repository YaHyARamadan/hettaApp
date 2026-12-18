import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// A named place on the map: what the reverse geocoder returns for a point,
/// or what a search suggests.
final class Place extends Equatable {
  const Place({required this.point, required this.street, required this.city});

  final GeoPoint point;
  final String street;
  final String city;

  factory Place.fromNominatim(Map<String, dynamic> json) {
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
    return Place(
      point: GeoPoint(lat, lon),
      street: suburb.isEmpty || suburb == street ? street : '$street, $suburb',
      city: city,
    );
  }

  @override
  List<Object?> get props => [point, street, city];
}
