import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

List<String> _texts(Object? value) =>
    value is List ? [for (final v in value) '$v'] : const [];

String _hhmm(Object? value) {
  final String text = '${value ?? ''}';
  return text.length >= 5 ? text.substring(0, 5) : '';
}

class PlacesService {
  static const int maxPictures = 30;
  static const int maxAmenities = 12;
  static const int nearbyLimit = 10;
  static const double nearbyMaxKm = 30;
  static final RegExp _hhmmRegex = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  Future<List<PartnerPlace>> list({String? categoryId, String? id}) =>
      supabaseGuard(() async {
        var query = AppServices.supabase.from('partner_places').select();
        if (categoryId != null) query = query.eq('category_id', categoryId);
        if (id != null) query = query.eq('id', id);
        final rows = await query.order('name_en', ascending: true);
        return [
          for (final row in rows)
            PartnerPlace(
              id: '${row['id']}',
              categoryId: '${row['category_id'] ?? ''}',
              nameEn: '${row['name_en'] ?? ''}',
              nameAr: '${row['name_ar'] ?? ''}',
              address: '${row['address'] ?? ''}',
              point: GeoPoint(
                (row['lat'] as num).toDouble(),
                (row['lng'] as num).toDouble(),
              ),
              phone: '${row['phone'] ?? ''}',
              email: '${row['email'] ?? ''}',
              active: row['active'] == true,
              descriptionEn: '${row['description_en'] ?? ''}',
              descriptionAr: '${row['description_ar'] ?? ''}',
              opensAt: _hhmm(row['opens_at']),
              closesAt: _hhmm(row['closes_at']),
              acceptsOrders: row['accepts_orders'] != false,
              logoUrl: '${row['logo_url'] ?? ''}',
              coverUrl: '${row['cover_url'] ?? ''}',
              rating: (row['rating'] as num?)?.toDouble(),
              priceForTwoPiasters: (row['price_for_two_piasters'] as num?)
                  ?.toInt(),
              discountPercent: (row['discount_percent'] as num?)?.toInt(),
              menuImages: _texts(row['menu_images']),
              galleryImages: _texts(row['gallery_images']),
              amenities: _texts(row['amenities']),
            ),
        ];
      });

  Future<PartnerPlace> byId(String id) async {
    final List<PartnerPlace> found = await list(id: id);
    if (found.isEmpty) throw const FormatException('Store not found.');
    return found.first;
  }

  static bool isValid(PartnerPlace place) {
    final double? rating = place.rating;
    final int? discount = place.discountPercent;
    final int? forTwo = place.priceForTwoPiasters;
    bool time(String value) => value.isEmpty || _hhmmRegex.hasMatch(value);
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

  Future<void> save(PartnerPlace place) async {
    if (!isValid(place)) {
      throw const ValidationFailure('Check the names, map point and page.');
    }
    await supabaseGuard(() async {
      final Map<String, dynamic> row = {
        'category_id': place.categoryId.isEmpty ? null : place.categoryId,
        'name_en': place.nameEn.trim(),
        'name_ar': place.nameAr.trim(),
        'address': place.address.trim(),
        'lat': place.point.latitude,
        'lng': place.point.longitude,
        'phone': place.phone.trim(),
        'email': place.email.trim(),
        'active': place.active,
        'description_en': place.descriptionEn.trim(),
        'description_ar': place.descriptionAr.trim(),
        'opens_at': place.opensAt.isEmpty ? null : place.opensAt,
        'closes_at': place.closesAt.isEmpty ? null : place.closesAt,
        'accepts_orders': place.acceptsOrders,
        'logo_url': place.logoUrl,
        'cover_url': place.coverUrl,
        'rating': place.rating,
        'price_for_two_piasters': place.priceForTwoPiasters,
        'discount_percent': place.discountPercent,
        'menu_images': place.menuImages,
        'gallery_images': place.galleryImages,
        'amenities': place.amenities,
      };
      if (place.isNew) {
        await AppServices.supabase.from('partner_places').insert(row);
      } else {
        await AppServices.supabase
            .from('partner_places')
            .update(row)
            .eq('id', place.id);
      }
    });
  }

  Future<void> delete(String placeId) => supabaseGuard(
    () =>
        AppServices.supabase.from('partner_places').delete().eq('id', placeId),
  );

  Future<List<NearbyPlace>> getNearby({GeoPoint? from}) async {
    final List<PartnerPlace> places = await list();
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
      found.removeWhere(
        (p) => p.distanceKm == null || p.distanceKm! > nearbyMaxKm,
      );
      found.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    } else {
      found.sort(
        (a, b) => (b.place.rating ?? -1).compareTo(a.place.rating ?? -1),
      );
    }
    return found.take(nearbyLimit).toList();
  }
}
