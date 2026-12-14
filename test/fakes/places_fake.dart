import 'package:hetta/features/places/data/datasources/places_remote_datasource.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// Two partner places in Alexandria, near the home fake's customer point:
/// a restaurant with its whole page (cover, logo, menu, photos, amenities,
/// hours) and a shop with only the basics.
final class PlacesMockDataSource implements PlacesRemoteDataSource {
  PlacesMockDataSource();

  final List<PartnerPlace> _places = [
    const PartnerPlace(
      id: 'place-grill',
      categoryId: 'food',
      nameEn: 'Hetta Grill',
      nameAr: 'حتة جريل',
      address: 'Fouad St, Alexandria',
      point: GeoPoint(31.2010, 29.9200),
      phone: '+201000000001',
      descriptionEn: 'Grills and sandwiches, cooked on charcoal.',
      descriptionAr: 'مشويات وساندوتشات على الفحم.',
      opensAt: '12:00',
      closesAt: '23:30',
      logoUrl: 'assets/images/products/burger.png',
      coverUrl: 'assets/images/home/offer_pizza.png',
      rating: 4.6,
      priceForTwoPiasters: 35000,
      discountPercent: 15,
      menuImages: [
        'assets/images/products/burger.png',
        'assets/images/products/fries.png',
      ],
      galleryImages: [
        'assets/images/products/chicken_bucket.png',
        'assets/images/products/cola.png',
        'assets/images/products/cake.png',
      ],
      amenities: ['wifi', 'ac', 'family', 'parking'],
    ),
    const PartnerPlace(
      id: 'place-market',
      categoryId: 'grocery',
      nameEn: 'Corner Market',
      nameAr: 'ماركت الناصية',
      address: 'Sporting, Alexandria',
      point: GeoPoint(31.2150, 29.9400),
      rating: 4.1,
    ),
  ];

  @override
  Future<List<PartnerPlace>> list({String? categoryId, String? id}) async => [
    for (final PartnerPlace p in _places)
      if ((categoryId == null || p.categoryId == categoryId) &&
          (id == null || p.id == id))
        p,
  ];

  @override
  Future<void> save(PartnerPlace place) async {
    _places.removeWhere((p) => p.id == place.id);
    _places.add(place);
  }

  @override
  Future<void> delete(String placeId) async =>
      _places.removeWhere((p) => p.id == placeId);
}
