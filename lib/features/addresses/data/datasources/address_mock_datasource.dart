import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';

/// Dev-only data source. Replace it with AddressRemoteDataSourceImpl when the
/// backend is available.
final class AddressMockDataSource implements AddressRemoteDataSource {
  const AddressMockDataSource();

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
    ];
  }
}
