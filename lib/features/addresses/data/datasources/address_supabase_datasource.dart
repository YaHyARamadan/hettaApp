import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The signed-in user's addresses. Row level security limits the query to
/// their own rows.
final class AddressSupabaseDataSource implements AddressRemoteDataSource {
  const AddressSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<AddressModel>> getAddresses({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await _client
            .from('addresses')
            .select('id,type,label,street,city,is_default,lat,lng')
            .order('is_default', ascending: false)
            .order('created_at', ascending: true);
        return rows.map(AddressModel.fromJson).toList();
      });

  @override
  Future<AddressModel> addAddress(NewAddressModel address) =>
      supabaseGuard(() async {
        // user_id defaults to auth.uid(); row level security enforces it.
        final row = await _client
            .from('addresses')
            .insert(address.toJson())
            .select('id,type,label,street,city,is_default,lat,lng')
            .single();
        return AddressModel.fromJson(row);
      });

  @override
  Future<void> setDefaultAddress(String addressId) => supabaseGuard(
    () => _client.rpc('set_default_address', params: {'address_id': addressId}),
  );

  @override
  Future<void> deleteAddress(String addressId) => supabaseGuard(
    () => _client.from('addresses').delete().eq('id', addressId),
  );
}
