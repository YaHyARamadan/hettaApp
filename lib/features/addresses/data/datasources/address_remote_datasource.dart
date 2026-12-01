import 'package:hetta/features/addresses/data/models/address_model.dart';

/// API contract: GET /addresses with the `Accept-Language: ar|en` header.
/// Response: a list of {id, type: home|work|other, label, street, city,
/// isDefault}.
abstract interface class AddressRemoteDataSource {
  Future<List<AddressModel>> getAddresses({required String languageCode});
}
