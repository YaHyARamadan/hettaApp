import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/usecases/places_usecases.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

void main() {
  // Alexandria: Raml station, Sporting, and Cairo far away.
  const GeoPoint raml = GeoPoint(31.2001, 29.9187);
  const PartnerPlace near = PartnerPlace(
    id: 'near',
    point: GeoPoint(31.2010, 29.9200),
    rating: 3.9,
  );
  const PartnerPlace further = PartnerPlace(
    id: 'further',
    point: GeoPoint(31.2150, 29.9400),
    rating: 4.8,
  );
  const PartnerPlace cairo = PartnerPlace(
    id: 'cairo',
    point: GeoPoint(30.0444, 31.2357),
    rating: 5,
  );
  const PartnerPlace hidden = PartnerPlace(
    id: 'hidden',
    point: GeoPoint(31.2002, 29.9188),
    active: false,
  );

  test('distance is the great-circle distance in km', () {
    expect(raml.distanceKmTo(raml), 0);
    // Alexandria to Cairo is about 180 km in a straight line.
    expect(raml.distanceKmTo(cairo.point), closeTo(180, 5));
  });

  test('closest first, hidden and far away places left out', () {
    final List<NearbyPlace> found = GetNearbyPlacesUseCase.nearest([
      further,
      cairo,
      hidden,
      near,
    ], raml);
    expect(found.map((p) => p.place.id), ['near', 'further']);
    expect(found.first.distanceKm, lessThan(0.5));
  });

  test('without the customer location: best rated first, no distance', () {
    final List<NearbyPlace> found = GetNearbyPlacesUseCase.nearest([
      near,
      further,
      cairo,
    ], null);
    expect(found.map((p) => p.place.id), ['cairo', 'further', 'near']);
    expect(found.every((p) => p.distanceKm == null), isTrue);
  });

  test('an edit keeps the fields the editor does not show', () {
    const PartnerPlace place = PartnerPlace(
      id: 'p',
      nameEn: 'Grill',
      opensAt: '10:00',
      closesAt: '23:00',
      descriptionAr: 'مشويات',
      coverUrl: 'cover.jpg',
      rating: 4.5,
      priceForTwoPiasters: 30000,
      menuImages: ['m1.jpg'],
      amenities: ['wifi'],
    );
    final PartnerPlace edited = place.copyWith(nameEn: 'Grill House');
    expect(edited.nameEn, 'Grill House');
    expect(
      edited,
      isA<PartnerPlace>()
          .having((p) => p.opensAt, 'opensAt', '10:00')
          .having((p) => p.descriptionAr, 'descriptionAr', 'مشويات')
          .having((p) => p.coverUrl, 'coverUrl', 'cover.jpg')
          .having((p) => p.rating, 'rating', 4.5)
          .having((p) => p.menuImages, 'menuImages', ['m1.jpg'])
          .having((p) => p.amenities, 'amenities', ['wifi']),
    );
    expect(place.copyWith(rating: () => null).rating, isNull);
  });
}
