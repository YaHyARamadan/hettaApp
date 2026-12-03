import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';

final class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  const AddressRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AddressModel>> getAddresses({
    required String languageCode,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.addresses,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Addresses response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map) AddressModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<AddressModel> addAddress(NewAddressModel address) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.addresses,
      data: address.toJson(),
    );
    final Map<String, dynamic>? data = response.data;
    if (data == null) {
      throw const FormatException('Address response is empty.');
    }
    return AddressModel.fromJson(data);
  }
}
