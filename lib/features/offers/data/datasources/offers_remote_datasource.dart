import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/offers/data/models/offer_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// API contract: GET /offers with the `Accept-Language: ar|en` header →
/// [{id, title, subtitle, imageUrl}].
abstract interface class OffersRemoteDataSource {
  Future<List<OfferModel>> getOffers({required String languageCode});
}

final class OffersRemoteDataSourceImpl implements OffersRemoteDataSource {
  const OffersRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<OfferModel>> getOffers({required String languageCode}) async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.offers,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Offers response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map) OfferModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}

final class OffersSupabaseDataSource implements OffersRemoteDataSource {
  const OffersSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<OfferModel>> getOffers({
    required String languageCode,
  }) => supabaseGuard(() async {
    final rows = await _client
        .from('offers')
        .select(
          'id,${SupabaseColumns.localized('title', languageCode)},'
          '${SupabaseColumns.localized('subtitle', languageCode)},image_url',
        )
        .order('sort');
    return rows.map(OfferModel.fromJson).toList();
  });
}

/// Dev-only offers, matching the Supabase seed.
final class OffersMockDataSource implements OffersRemoteDataSource {
  const OffersMockDataSource({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  @override
  Future<List<OfferModel>> getOffers({required String languageCode}) async {
    await Future<void>.delayed(delay);
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    return [
      OfferModel(
        id: 'half-off',
        title: ar ? 'خصم لحد 50%' : 'Up to 50% OFF',
        subtitle: ar ? 'اطلب دلوقتي' : 'Shop now',
        imageUrl: '',
      ),
      OfferModel(
        id: 'bogo',
        title: ar ? 'اشتري 1 وخد 1 ببلاش' : 'Buy 1 Get 1 Free',
        subtitle: ar ? 'اطلب دلوقتي' : 'Order now',
        imageUrl: 'assets/images/home/offer_pizza.png',
      ),
      OfferModel(
        id: 'food',
        title: ar ? 'عرض الأكل' : 'Food Offer',
        subtitle: ar ? 'خصم لحد 30%' : 'Up to 30% OFF',
        imageUrl: '',
      ),
      OfferModel(
        id: 'grocery',
        title: ar ? 'عرض البقالة' : 'Grocery Offer',
        subtitle: ar ? 'خصم لحد 40%' : 'Up to 40% OFF',
        imageUrl: '',
      ),
    ];
  }
}
