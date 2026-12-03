/// Helpers for the Supabase schema, where text is stored once per language
/// (`name_en`, `name_ar`).
abstract final class SupabaseColumns {
  /// The language suffix for [languageCode]: `ar` for Arabic, else `en`.
  static String lang(String languageCode) =>
      languageCode.toLowerCase().startsWith('ar') ? 'ar' : 'en';

  /// A PostgREST select item that reads `<base>_<lang>` under the name
  /// [base], for example `name:name_ar`.
  static String localized(String base, String languageCode) =>
      '$base:${base}_${lang(languageCode)}';

  /// The product columns every product query selects, in the shape
  /// ProductModel.fromJson reads.
  static String product(String languageCode) => [
    'id',
    localized('name', languageCode),
    localized('description', languageCode),
    'price_piasters',
    'original_price_piasters',
    'image_url',
    'category_id',
    'rating',
    'store_id',
  ].join(',');
}
