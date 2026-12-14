import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';

/// Dev-only data source. It keeps added addresses in memory, so the add
/// address flow can be tried without a backend.
final class AddressMockDataSource implements AddressRemoteDataSource {
  AddressMockDataSource();

  final List<AddressModel> _added = [];
  final Set<String> _removed = {};
  String _defaultId = 'home';

  @override
  Future<List<AddressModel>> getAddresses({
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final bool isArabic = languageCode.toLowerCase().startsWith('ar');
    final String city = isArabic ? 'الإسكندرية، مصر' : 'Alexandria, Egypt';
    final List<AddressModel> all = [
      AddressModel(
        id: 'home',
        type: 'home',
        label: isArabic ? 'البيت' : 'Home',
        street: isArabic ? '123 شارع مين' : '123 Main Street',
        city: city,
        isDefault: _defaultId == 'home',
        latitude: 31.2001,
        longitude: 29.9187,
      ),
      AddressModel(
        id: 'work',
        type: 'work',
        label: isArabic ? 'الشغل' : 'Work',
        street: isArabic ? '45 شارع البيزنس' : '45 Business Ave',
        city: city,
        isDefault: _defaultId == 'work',
        latitude: 31.2156,
        longitude: 29.9553,
      ),
      AddressModel(
        id: 'grandma',
        type: 'other',
        label: isArabic ? 'بيت تيتة' : "Grandma's House",
        street: isArabic ? '12 شارع النصر' : '12 El-Nasr St',
        city: city,
        isDefault: _defaultId == 'grandma',
      ),
      ..._added,
    ];
    return [
      for (final AddressModel a in all)
        if (!_removed.contains(a.id)) a,
    ];
  }

  @override
  Future<void> setDefaultAddress(String addressId) async {
    _defaultId = addressId;
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    _removed.add(addressId);
    _added.removeWhere((a) => a.id == addressId);
  }

  @override
  Future<AddressModel> addAddress(NewAddressModel address) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final AddressModel created = AddressModel(
      id: 'added-${_added.length + 1}',
      type: address.type,
      label: address.label,
      street: address.street,
      city: address.city,
      isDefault: false,
      latitude: address.latitude,
      longitude: address.longitude,
    );
    _added.add(created);
    return created;
  }
}
