import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class PlacesRemoteDataSource {
  Future<List<PartnerPlace>> list({String? categoryId, String? id});
  Future<void> save(PartnerPlace place);
  Future<void> delete(String placeId);
}

List<String> _texts(Object? value) =>
    value is List ? [for (final v in value) '$v'] : const [];

String _hhmm(Object? value) {
  final String text = '${value ?? ''}';
  return text.length >= 5 ? text.substring(0, 5) : '';
}

final class PlacesSupabaseDataSource implements PlacesRemoteDataSource {
  const PlacesSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<PartnerPlace>> list({String? categoryId, String? id}) =>
      supabaseGuard(() async {
        var query = _client.from('partner_places').select();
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

  @override
  Future<void> save(PartnerPlace place) => supabaseGuard(() async {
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
      await _client.from('partner_places').insert(row);
    } else {
      await _client.from('partner_places').update(row).eq('id', place.id);
    }
  });

  @override
  Future<void> delete(String placeId) => supabaseGuard(
    () => _client.from('partner_places').delete().eq('id', placeId),
  );
}
