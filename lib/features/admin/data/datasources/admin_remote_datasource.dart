import 'dart:typed_data';

import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException, SupabaseClient;

abstract interface class AdminRemoteDataSource {
  Future<List<StaffOrder>> getOrders();
  Future<void> setOrderStatus(String orderId, OrderStatus status);
  Future<List<ManagedProduct>> getProducts({String? storeId});
  Future<List<Category>> getCategories(String languageCode);
  Future<void> saveProduct(ManagedProduct product);
  Future<void> deleteProduct(String productId);
  Future<String> uploadPicture(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  });
  Future<List<ManagedOffer>> getOffers({String? storeId});
  Future<List<PromoCode>> getPromos({String? storeId});
  Future<void> savePromo(PromoCode promo);
  Future<void> deletePromo(String code);
  Future<void> createStoreOwner(String storeId, NewStaffAccount account);
  Future<void> saveOffer(ManagedOffer offer);
  Future<void> deleteOffer(String offerId);
  Future<List<TeamMember>> getTeam();
  Future<List<ActivityEntry>> getActivity();
  Future<void> setRole(String email, UserRole role);
  Future<void> createStaff(NewStaffAccount account);
}

int? _intOrNull(Object? value) => value == null ? null : int.tryParse('$value');

/// A readable, unique id for a new row: the English name as a slug, plus a
/// short time stamp so two products with one name don't clash.
String newId(String name) {
  final String slug = name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final String stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  return '${slug.isEmpty ? 'item' : slug}-$stamp';
}

final class AdminSupabaseDataSource implements AdminRemoteDataSource {
  const AdminSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<StaffOrder>> getOrders() => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>('staff_orders');
    return [
      for (final row in rows)
        StaffOrderModel.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  });

  @override
  Future<void> setOrderStatus(String orderId, OrderStatus status) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'admin_set_order_status',
          params: {
            'order_id': int.tryParse(orderId) ?? -1,
            'new_status': status.name,
          },
        ),
      );

  @override
  Future<List<ManagedProduct>> getProducts({String? storeId}) =>
      supabaseGuard(() async {
        var query = _client
            .from('products')
            .select(
              'id,category_id,name_en,name_ar,description_en,description_ar,'
              'price_piasters,original_price_piasters,image_url,is_popular,store_id',
            );
        query = storeId == null
            ? query.isFilter('store_id', null)
            : query.eq('store_id', storeId);
        final rows = await query
            .order('category_id', ascending: true)
            .order('sort', ascending: true);
        return [
          for (final json in rows)
            ManagedProduct(
              id: '${json['id']}',
              categoryId: '${json['category_id'] ?? ''}',
              nameEn: '${json['name_en'] ?? ''}',
              nameAr: '${json['name_ar'] ?? ''}',
              descriptionEn: '${json['description_en'] ?? ''}',
              descriptionAr: '${json['description_ar'] ?? ''}',
              priceInPiasters: _intOrNull(json['price_piasters']) ?? 0,
              originalPriceInPiasters: _intOrNull(
                json['original_price_piasters'],
              ),
              imageUrl: '${json['image_url'] ?? ''}',
              isPopular: json['is_popular'] == true,
              storeId: json['store_id']?.toString(),
            ),
        ];
      });

  @override
  Future<List<Category>> getCategories(String languageCode) => supabaseGuard(
    () async {
      final String name = languageCode == 'ar' ? 'name_ar' : 'name_en';
      final rows = await _client
          .from('categories')
          .select('id,name:$name,image_url')
          .order('sort', ascending: true);
      return [for (final json in rows) CategoryModel.fromJson(json).toEntity()];
    },
  );

  @override
  Future<void> saveProduct(ManagedProduct product) => supabaseGuard(() async {
    await _client.from('products').upsert({
      'id': product.isNew ? newId(product.nameEn) : product.id,
      'category_id': product.categoryId,
      'name_en': product.nameEn.trim(),
      'name_ar': product.nameAr.trim(),
      'description_en': product.descriptionEn.trim(),
      'description_ar': product.descriptionAr.trim(),
      'price_piasters': product.priceInPiasters,
      'original_price_piasters': product.originalPriceInPiasters,
      'image_url': product.imageUrl,
      'is_popular': product.isPopular,
      'store_id': product.storeId,
    });
  });

  @override
  Future<void> deleteProduct(String productId) => supabaseGuard(
    () => _client.from('products').delete().eq('id', productId),
  );

  @override
  Future<String> uploadPicture(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  }) => supabaseGuard(() async {
    // A restaurant may only write into its own folder (migration 0017).
    final String folder = storeId == null ? 'items' : 'stores/$storeId';
    final String path =
        '$folder/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await _client.storage
        .from('catalog')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    return _client.storage.from('catalog').getPublicUrl(path);
  });

  @override
  Future<List<ManagedOffer>> getOffers({String? storeId}) =>
      supabaseGuard(() async {
        var query = _client
            .from('offers')
            // '*': works before and after migration 0017 (featured, theme).
            .select();
        query = storeId == null
            ? query.isFilter('store_id', null)
            : query.eq('store_id', storeId);
        final rows = await query.order('sort', ascending: true);
        return [
          for (final json in rows)
            ManagedOffer(
              id: '${json['id']}',
              titleEn: '${json['title_en'] ?? ''}',
              titleAr: '${json['title_ar'] ?? ''}',
              subtitleEn: '${json['subtitle_en'] ?? ''}',
              subtitleAr: '${json['subtitle_ar'] ?? ''}',
              imageUrl: '${json['image_url'] ?? ''}',
              active: json['active'] == true,
              storeId: json['store_id']?.toString(),
              featured: json['featured'] == true,
              theme: OfferTheme.parse(json['theme']),
              priority: _intOrNull(json['priority']) ?? 0,
            ),
        ];
      });

  @override
  Future<void> saveOffer(ManagedOffer offer) => supabaseGuard(() async {
    final Map<String, Object?> row = {
      'id': offer.isNew ? newId(offer.titleEn) : offer.id,
      'title_en': offer.titleEn.trim(),
      'title_ar': offer.titleAr.trim(),
      'subtitle_en': offer.subtitleEn.trim(),
      'subtitle_ar': offer.subtitleAr.trim(),
      'image_url': offer.imageUrl,
      'active': offer.active,
      'store_id': offer.storeId,
    };
    try {
      await _client.from('offers').upsert({
        ...row,
        'featured': offer.featured,
        'theme': offer.theme.name,
        'priority': offer.priority.clamp(0, 100),
      });
    } on PostgrestException catch (error) {
      // PGRST204: a column the database does not have yet (before
      // migration 0017). Save the offer without its style.
      if (error.code != 'PGRST204') rethrow;
      await _client.from('offers').upsert(row);
    }
  });

  @override
  Future<void> deleteOffer(String offerId) =>
      supabaseGuard(() => _client.from('offers').delete().eq('id', offerId));

  @override
  Future<List<PromoCode>> getPromos({String? storeId}) =>
      supabaseGuard(() async {
        var query = _client.from('promo_codes').select();
        query = storeId == null
            ? query.isFilter('store_id', null)
            : query.eq('store_id', storeId);
        final rows = await query.order('code', ascending: true);
        return [
          for (final row in rows)
            PromoCode(
              code: '${row['code']}',
              percentOff: _intOrNull(row['percent_off']) ?? 0,
              onDelivery: row['kind'] == 'delivery',
              storeId: row['store_id']?.toString(),
              expiresAt: DateTime.tryParse('${row['expires_at']}')?.toLocal(),
              maxUses: _intOrNull(row['max_uses']),
              used: _intOrNull(row['used']) ?? 0,
              active: row['active'] == true,
              showOnHome: row['show_on_home'] == true,
            ),
        ];
      });

  @override
  Future<void> savePromo(PromoCode promo) => supabaseGuard(
    () => _client.from('promo_codes').upsert({
      'code': promo.code,
      'percent_off': promo.percentOff,
      'kind': promo.onDelivery ? 'delivery' : 'order',
      'store_id': promo.storeId,
      'expires_at': promo.expiresAt?.toUtc().toIso8601String(),
      'max_uses': promo.maxUses,
      'active': promo.active,
      // Only Hetta-wide codes can be on the home page.
      'show_on_home': promo.storeId == null && promo.showOnHome,
    }),
  );

  @override
  Future<void> deletePromo(String code) => supabaseGuard(
    () => _client.from('promo_codes').delete().eq('code', code),
  );

  @override
  Future<void> createStoreOwner(String storeId, NewStaffAccount account) =>
      supabaseGuard(
        () => _client.rpc<dynamic>(
          'admin_create_store_owner',
          params: {
            'store': storeId,
            'email': account.email.trim(),
            'password': account.password,
            'full_name': account.name.trim(),
            'phone': account.phone.trim(),
          },
        ),
      );

  @override
  Future<List<TeamMember>> getTeam() => supabaseGuard(() async {
    final (List<dynamic> rows, String? owner) = await (
      _client.rpc<List<dynamic>>('admin_team'),
      _superAdminId(),
    ).wait;
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        TeamMember(
          id: '${row['id']}',
          email: '${row['email'] ?? ''}',
          name: '${row['full_name'] ?? ''}',
          phone: '${row['phone'] ?? ''}',
          role: UserRole.parse(row['role']),
          activeOrders: _intOrNull(row['active_orders']) ?? 0,
          deliveredToday: _intOrNull(row['delivered_today']) ?? 0,
          deliveredTotal: _intOrNull(row['delivered_total']) ?? 0,
          extraFeesInPiasters: _intOrNull(row['extra_fees_piasters']) ?? 0,
          isSuperAdmin: owner != null && '${row['id']}' == owner,
        ),
    ];
  });

  /// The protected owner (migration 0031); none on an older database.
  Future<String?> _superAdminId() async {
    try {
      final Object? id = await _client.rpc<Object?>('super_admin_id');
      return id == null ? null : '$id';
    } on PostgrestException {
      return null;
    }
  }

  @override
  Future<List<ActivityEntry>> getActivity() => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>(
      'admin_activity',
    );
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        ActivityEntry(
          orderId: '${row['order_id']}',
          actorName: '${row['actor_name'] ?? ''}',
          actorRole: '${row['actor_role'] ?? ''}',
          kind: '${row['kind'] ?? ''}',
          detail: '${row['detail'] ?? ''}',
          at:
              DateTime.tryParse('${row['created_at']}')?.toLocal() ??
              DateTime.fromMillisecondsSinceEpoch(0),
        ),
    ];
  });

  @override
  Future<void> createStaff(NewStaffAccount account) => supabaseGuard(
    () => _client.rpc<dynamic>(
      'admin_create_staff',
      params: {
        'email': account.email.trim(),
        'password': account.password,
        'full_name': account.name.trim(),
        'phone': account.phone.trim(),
        'new_role': account.role.name,
      },
    ),
  );

  @override
  Future<void> setRole(String email, UserRole role) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_set_role',
      params: {'email': email, 'new_role': role.name},
    ),
  );
}
