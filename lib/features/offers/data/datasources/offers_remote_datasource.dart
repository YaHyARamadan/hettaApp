import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Every active offer, Hetta's and every restaurant's, in the user's
/// language; big banners first.
abstract interface class OffersRemoteDataSource {
  Future<List<OfferModel>> getOffers({required String languageCode});
}

final class OffersSupabaseDataSource implements OffersRemoteDataSource {
  const OffersSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<OfferModel>> getOffers({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('offers')
            // '*' keeps it working before and after migration 0017 (which adds
            // featured and theme); the title and subtitle come localized.
            .select(
              '*,${SupabaseColumns.localized('title', languageCode)},'
              '${SupabaseColumns.localized('subtitle', languageCode)}',
            )
            .order('sort', ascending: true);
        return rows.map(OfferModel.fromJson).toList();
      });
}
