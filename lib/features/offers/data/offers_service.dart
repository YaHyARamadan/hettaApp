import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/shared/domain/entities/offer.dart';

class OffersService {
  Future<List<Offer>> getOffers({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('offers')
            .select(
              '*,${SupabaseColumns.localized('title', languageCode)},'
              '${SupabaseColumns.localized('subtitle', languageCode)}',
            )
            .order('sort', ascending: true);
        return [for (final row in rows) OfferModel.fromJson(row).toEntity()];
      });
}
