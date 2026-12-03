import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';

/// Dev-only data source. It keeps added addresses in memory, so the add
/// address flow can be tried without a backend.
final class AddressMockDataSource implements AddressRemoteDataSource {
  AddressMockDataSource();

  final List<AddressModel> _added = [];

  @override
  Future<List<AddressModel>> getAddresses({
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final bool isArabic = languageCode.toLowerCase().startsWith('ar');
    final String city = isArabic ? 'الإسكندرية، مصر' : 'Alexandria, Egypt';
    return [
      AddressModel(
        id: 'home',
        type: 'home',
        label: isArabic ? 'البيت' : 'Home',
        street: isArabic ? '123 شارع مين' : '123 Main Street',
        city: city,
        isDefault: true,
      ),
      AddressModel(
        id: 'work',
        type: 'work',
        label: isArabic ? 'الشغل' : 'Work',
        street: isArabic ? '45 شارع البيزنس' : '45 Business Ave',
        city: city,
        isDefault: false,
      ),
      AddressModel(
        id: 'grandma',
        type: 'other',
        label: isArabic ? 'بيت تيتة' : "Grandma's House",
        street: isArabic ? '12 شارع النصر' : '12 El-Nasr St',
        city: city,
        isDefault: false,
      ),
      ..._added,
    ];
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
    );
    _added.add(created);
    return created;
  }
}
