import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/data/models/home_content_model.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Builds the home page from the catalog tables and the user's profile.
final class HomeSupabaseDataSource implements HomeRemoteDataSource {
  const HomeSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<HomeContentModel> getHome({
    required String languageCode,
  }) => supabaseGuard(() async {
    final String? userId = _client.auth.currentUser?.id;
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
            '${SupabaseColumns.localized('subtitle', languageCode)},image_url',
          )
          .order('sort', ascending: true),
      _client
          .from('products')
          .select(SupabaseColumns.product(languageCode))
          .eq('is_popular', true)
          .order('sort', ascending: true),
      _client.from('notifications').select('id').limit(1),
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
    );
  });
}
