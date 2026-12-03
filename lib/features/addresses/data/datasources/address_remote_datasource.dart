import 'package:hetta/features/addresses/data/models/address_model.dart';

/// API contract: GET /addresses with the `Accept-Language: ar|en` header.
/// Response: a list of {id, type: home|work|other, label, street, city,
/// isDefault}.
///
/// POST /addresses with {type, label, street, city, lat, lng}. Response: the
/// created address, in the same shape.
abstract interface class AddressRemoteDataSource {
  Future<List<AddressModel>> getAddresses({required String languageCode});

  Future<AddressModel> addAddress(NewAddressModel address);

  Future<void> setDefaultAddress(String addressId);

  Future<void> deleteAddress(String addressId);
}
