import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Reads the delivery rules and the user's membership.
abstract interface class PricingRemoteDataSource {
  Future<Pricing> getPricing();
}

/// `app_settings` has one public row; `profiles.is_plus` is the user's own.
final class PricingSupabaseDataSource implements PricingRemoteDataSource {
  const PricingSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<Pricing> getPricing() => supabaseGuard(() async {
    final Map<String, dynamic> settings = await _client
        .from('app_settings')
        .select('delivery_fee_piasters,free_delivery_from_piasters,eta_minutes')
        .single();
    final String? userId = _client.auth.currentUser?.id;
    bool member = false;
    if (userId != null) {
      final Map<String, dynamic>? profile = await _client
          .from('profiles')
          .select('is_plus')
          .eq('id', userId)
          .maybeSingle();
      member = profile?['is_plus'] == true;
    }
    return Pricing(
      deliveryFeeInPiasters: settings['delivery_fee_piasters'] as int,
      freeDeliveryFromInPiasters:
          settings['free_delivery_from_piasters'] as int,
      etaMinutes: settings['eta_minutes'] as int,
      isMember: member,
    );
  });
}
