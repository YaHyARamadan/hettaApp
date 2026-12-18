import 'dart:typed_data';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException;

int? _intOrNull(Object? value) => value == null ? null : int.tryParse('$value');

String _newId(String name) {
  final String slug = name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final String stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  return '${slug.isEmpty ? 'item' : slug}-$stamp';
}

class AdminService {
  static final RegExp _promoRegex = RegExp(r'^[A-Z0-9]{3,20}$');
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<List<StaffOrder>> getOrders() => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      'staff_orders',
    );
    return [
      for (final row in rows)
        StaffOrderModel.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  });

  Future<void> setOrderStatus(String orderId, OrderStatus status) =>
      supabaseGuard(
        () => AppServices.supabase.rpc<void>(
          'admin_set_order_status',
          params: {
            'order_id': int.tryParse(orderId) ?? -1,
            'new_status': status.name,
          },
        ),
      );

  Future<List<ManagedProduct>> getProducts({String? storeId}) =>
      supabaseGuard(() async {
        var query = AppServices.supabase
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

  Future<List<Category>> getCategories(String languageCode) =>
      supabaseGuard(() async {
        final String name = languageCode == 'ar' ? 'name_ar' : 'name_en';
        final rows = await AppServices.supabase
            .from('categories')
            .select('id,name:$name,image_url')
            .order('sort', ascending: true);
        return [
          for (final json in rows) CategoryModel.fromJson(json).toEntity(),
        ];
      });

  Future<void> saveProduct(ManagedProduct product) async {
    if (product.nameEn.trim().isEmpty ||
        product.nameAr.trim().isEmpty ||
        product.categoryId.isEmpty ||
        product.priceInPiasters <= 0) {
      throw const ValidationFailure('Name, category and price are required.');
    }
    await supabaseGuard(() async {
      await AppServices.supabase.from('products').upsert({
        'id': product.isNew ? _newId(product.nameEn) : product.id,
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
  }

  Future<void> deleteProduct(String productId) => supabaseGuard(
    () => AppServices.supabase.from('products').delete().eq('id', productId),
  );

  Future<String> uploadPicture(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  }) => supabaseGuard(() async {
    final String folder = storeId == null ? 'items' : 'stores/$storeId';
    final String path =
        '$folder/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await AppServices.supabase.storage
        .from('catalog')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    return AppServices.supabase.storage.from('catalog').getPublicUrl(path);
  });

  Future<List<ManagedOffer>> getOffers({String? storeId}) =>
      supabaseGuard(() async {
        var query = AppServices.supabase.from('offers').select();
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

  Future<void> saveOffer(ManagedOffer offer) async {
    if (offer.titleEn.trim().isEmpty || offer.titleAr.trim().isEmpty) {
      throw const ValidationFailure('A title is required in both languages.');
    }
    await supabaseGuard(() async {
      final Map<String, Object?> row = {
        'id': offer.isNew ? _newId(offer.titleEn) : offer.id,
        'title_en': offer.titleEn.trim(),
        'title_ar': offer.titleAr.trim(),
        'subtitle_en': offer.subtitleEn.trim(),
        'subtitle_ar': offer.subtitleAr.trim(),
        'image_url': offer.imageUrl,
        'active': offer.active,
        'store_id': offer.storeId,
      };
      try {
        await AppServices.supabase.from('offers').upsert({
          ...row,
          'featured': offer.featured,
          'theme': offer.theme.name,
          'priority': offer.priority.clamp(0, 100),
        });
      } on PostgrestException catch (error) {
        if (error.code != 'PGRST204') rethrow;
        await AppServices.supabase.from('offers').upsert(row);
      }
    });
  }

  Future<void> deleteOffer(String offerId) => supabaseGuard(
    () => AppServices.supabase.from('offers').delete().eq('id', offerId),
  );

  Future<List<PromoCode>> getPromos({String? storeId}) =>
      supabaseGuard(() async {
        var query = AppServices.supabase.from('promo_codes').select();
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

  Future<void> savePromo(PromoCode promo) async {
    if (!_promoRegex.hasMatch(promo.code) ||
        promo.percentOff < 1 ||
        promo.percentOff > 100) {
      throw const ValidationFailure('Invalid promo code.');
    }
    await supabaseGuard(
      () => AppServices.supabase.from('promo_codes').upsert({
        'code': promo.code,
        'percent_off': promo.percentOff,
        'kind': promo.onDelivery ? 'delivery' : 'order',
        'store_id': promo.storeId,
        'expires_at': promo.expiresAt?.toUtc().toIso8601String(),
        'max_uses': promo.maxUses,
        'active': promo.active,
        'show_on_home': promo.storeId == null && promo.showOnHome,
      }),
    );
  }

  Future<void> deletePromo(String code) => supabaseGuard(
    () => AppServices.supabase.from('promo_codes').delete().eq('code', code),
  );

  Future<void> createStoreOwner(String storeId, NewStaffAccount account) async {
    if (account.name.trim().isEmpty ||
        !account.email.contains('@') ||
        account.password.length < 6) {
      throw const ValidationFailure('Name, email and a 6+ password.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<dynamic>(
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
  }

  Future<List<TeamMember>> getTeam() => supabaseGuard(() async {
    final (List<dynamic> rows, String? owner) = await (
      AppServices.supabase.rpc<List<dynamic>>('admin_team'),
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

  Future<String?> _superAdminId() async {
    try {
      final Object? id = await AppServices.supabase.rpc<Object?>(
        'super_admin_id',
      );
      return id == null ? null : '$id';
    } on PostgrestException {
      return null;
    }
  }

  Future<List<ActivityEntry>> getActivity() => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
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

  Future<void> createStaff(NewStaffAccount account) async {
    if (account.name.trim().isEmpty ||
        !_emailRegex.hasMatch(account.email.trim()) ||
        account.password.length < 6 ||
        account.role == UserRole.customer) {
      throw const ValidationFailure('Name, email and a 6+ password.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<dynamic>(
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
  }

  Future<void> setRole(String email, UserRole role) async {
    final String clean = email.trim().toLowerCase();
    if (!clean.contains('@')) {
      throw const ValidationFailure('Enter an email.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'admin_set_role',
        params: {'email': clean, 'new_role': role.name},
      ),
    );
  }
}
