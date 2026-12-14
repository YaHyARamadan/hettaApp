import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/data/models/home_content_model.dart';
import 'package:hetta/features/home/data/models/home_voucher_model.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Builds the home page from the catalog tables and the user's profile.
/// Products that belong to a restaurant (`store_id`) are left out: they show
/// on that restaurant's page only.
final class HomeSupabaseDataSource implements HomeRemoteDataSource {
  const HomeSupabaseDataSource(this._client);

  final SupabaseClient _client;

  static const int _discountedLimit = 12;

  @override
  Future<HomeContentModel> getHome({
    required String languageCode,
  }) => supabaseGuard(() async {
    final String? userId = _client.auth.currentUser?.id;
    final String productColumns = SupabaseColumns.product(languageCode);
    final results = await Future.wait([
      _client
          .from('categories')
          .select(
            'id,${SupabaseColumns.localized('name', languageCode)},image_url',
          )
          .order('sort', ascending: true),
      _client
          .from('offers')
          .select(
            'id,${SupabaseColumns.localized('title', languageCode)},'
            '${SupabaseColumns.localized('subtitle', languageCode)},'
            'image_url,theme,store_id,priority',
          )
          // Admins can read the hidden ones too; the home shows live ones.
          .eq('active', true)
          .order('priority', ascending: false)
          .order('sort', ascending: true),
      _client
          .from('products')
          .select(productColumns)
          .eq('is_popular', true)
          .isFilter('store_id', null)
          .order('sort', ascending: true),
      _client.from('notifications').select('id').limit(1),
      // A column can't be compared with another in a filter, so the sale
      // check (old price above the price) runs below.
      _client
          .from('products')
          .select(productColumns)
          .not('original_price_piasters', 'is', null)
          .isFilter('store_id', null)
          .order('sort', ascending: true)
          .limit(_discountedLimit * 3),
    ]);
    final List<Map<String, dynamic>> profile = userId == null
        ? const []
        : await _client.from('profiles').select('city').eq('id', userId);
    final String city = profile.isEmpty ? '' : '${profile.first['city'] ?? ''}';

    return HomeContentModel(
      deliveryCity: city,
      hasUnreadNotifications: results[3].isNotEmpty,
      categories: results[0].map(CategoryModel.fromJson).toList(),
      offers: results[1].map(OfferModel.fromJson).toList(),
      popularProducts: results[2].map(ProductModel.fromJson).toList(),
      discountedProducts: results[4]
          .map(ProductModel.fromJson)
          .where((p) => (p.originalPriceInPiasters ?? 0) > p.priceInPiasters)
          .take(_discountedLimit)
          .toList(),
      vouchers: await _vouchers(),
      userPoint: userId == null ? null : await _userPoint(userId),
    );
  });

  /// The coupons the admin put on the home page. A failure here leaves the
  /// strip out rather than the whole page.
  Future<List<HomeVoucherModel>> _vouchers() async {
    try {
      final rows = await _client.rpc<List<dynamic>>('home_vouchers');
      return [
        for (final row in rows.whereType<Map>())
          HomeVoucherModel.fromJson(Map<String, dynamic>.from(row)),
      ];
    } on PostgrestException {
      return const [];
    }
  }

  /// The map point of the customer's default address (else their newest).
  Future<GeoPoint?> _userPoint(String userId) async {
    try {
      final rows = await _client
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
