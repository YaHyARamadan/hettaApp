import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/entities/home_voucher.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeService {
  static const int _discountedLimit = 12;

  Future<HomeContent> getHome({required String languageCode}) =>
      supabaseGuard(() async {
        final String? userId = AppServices.supabase.auth.currentUser?.id;
        final String productColumns = SupabaseColumns.product(languageCode);
        final results = await Future.wait([
          AppServices.supabase
              .from('categories')
              .select(
                'id,${SupabaseColumns.localized('name', languageCode)},image_url',
              )
              .order('sort', ascending: true),
          AppServices.supabase
              .from('offers')
              .select(
                'id,${SupabaseColumns.localized('title', languageCode)},'
                '${SupabaseColumns.localized('subtitle', languageCode)},'
                'image_url,theme,store_id,priority',
              )
              .eq('active', true)
              .order('priority', ascending: false)
              .order('sort', ascending: true),
          AppServices.supabase
              .from('products')
              .select(productColumns)
              .eq('is_popular', true)
              .isFilter('store_id', null)
              .order('sort', ascending: true),
          AppServices.supabase.from('notifications').select('id').limit(1),
          AppServices.supabase
              .from('products')
              .select(productColumns)
              .not('original_price_piasters', 'is', null)
              .isFilter('store_id', null)
              .order('sort', ascending: true)
              .limit(_discountedLimit * 3),
        ]);
        final List<Map<String, dynamic>> profile = userId == null
            ? const []
            : await AppServices.supabase
                  .from('profiles')
                  .select('city')
                  .eq('id', userId);
        final String city = profile.isEmpty
            ? ''
            : '${profile.first['city'] ?? ''}';

        return HomeContent(
          deliveryCity: city,
          hasUnreadNotifications: results[3].isNotEmpty,
          categories: [
            for (final row in results[0]) CategoryModel.fromJson(row).toEntity(),
          ],
          offers: [
            for (final row in results[1]) OfferModel.fromJson(row).toEntity(),
          ],
          popularProducts: [
            for (final row in results[2]) ProductModel.fromJson(row).toEntity(),
          ],
          discountedProducts: results[4]
              .map(ProductModel.fromJson)
              .where((p) => (p.originalPriceInPiasters ?? 0) > p.priceInPiasters)
              .take(_discountedLimit)
              .map((m) => m.toEntity())
              .toList(),
          vouchers: await _vouchers(),
          userPoint: userId == null ? null : await _userPoint(userId),
        );
      });

  Future<List<HomeVoucher>> _vouchers() async {
    try {
      final rows = await AppServices.supabase.rpc<List<dynamic>>(
        'home_vouchers',
      );
      return [
        for (final row in rows.whereType<Map>())
          HomeVoucher.fromJson(Map<String, dynamic>.from(row)),
      ];
    } on PostgrestException {
      return const [];
    }
  }

  Future<GeoPoint?> _userPoint(String userId) async {
    try {
      final rows = await AppServices.supabase
          .from('addresses')
          .select('lat,lng')
          .eq('user_id', userId)
          .not('lat', 'is', null)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false)
          .limit(1);
      if (rows.isEmpty) return null;
      final num? lat = rows.first['lat'] as num?;
      final num? lng = rows.first['lng'] as num?;
      if (lat == null || lng == null || (lat == 0 && lng == 0)) return null;
      return GeoPoint(lat.toDouble(), lng.toDouble());
    } on PostgrestException {
      return null;
    }
  }
}
