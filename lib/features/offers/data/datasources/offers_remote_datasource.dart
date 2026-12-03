import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// API contract: GET /offers with the `Accept-Language: ar|en` header →
/// [{id, title, subtitle, imageUrl}].
abstract interface class OffersRemoteDataSource {
  Future<List<OfferModel>> getOffers({required String languageCode});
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
        .order('sort', ascending: true);
    return rows.map(OfferModel.fromJson).toList();
  });
}
