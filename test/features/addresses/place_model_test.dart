import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/addresses/data/models/place_model.dart';

void main() {
  test('reads a Nominatim result into street and city', () {
    final place = PlaceModel.fromNominatim({
      'lat': '31.2156',
      'lon': '29.9553',
      'display_name': '12, Corniche Road, Alexandria, Egypt',
      'address': {
        'house_number': '12',
        'road': 'Corniche Road',
        'suburb': 'Mansheya',
        'city': 'Alexandria',
      },
    });

    expect(place.latitude, 31.2156);
    expect(place.longitude, 29.9553);
    expect(place.street, '12 Corniche Road, Mansheya');
    expect(place.city, 'Alexandria');
  });

  test('falls back to the first part of the display name', () {
    final place = PlaceModel.fromNominatim({
      'lat': '31.2',
      'lon': '29.9',
      'display_name': 'Qaitbay Citadel, Alexandria, Egypt',
      'address': {'town': 'Alexandria'},
    });

    expect(place.street, 'Qaitbay Citadel');
    expect(place.city, 'Alexandria');
  });

  test('a result without coordinates is rejected', () {
    expect(
      () => PlaceModel.fromNominatim({'display_name': 'Nowhere'}),
      throwsFormatException,
    );
  });
}
