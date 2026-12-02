import 'package:shared_preferences/shared_preferences.dart';

/// Plain key/value storage for non-sensitive settings.
class LocalStorage {
  const LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _localeKey = 'locale';
  static const String _onboardingSeenKey = 'onboarding_seen';

  /// A language code such as `ar` or `en`, as saved by [setLocale].
  String? getLocale() => _prefs.getString(_localeKey);
  Future<void> setLocale(String locale) => _prefs.setString(_localeKey, locale);
  Future<void> removeLocale() => _prefs.remove(_localeKey);

  /// `false` until the user has seen the onboarding.
  bool getOnboardingSeen() => _prefs.getBool(_onboardingSeenKey) ?? false;
  Future<void> setOnboardingSeen(bool seen) =>
      _prefs.setBool(_onboardingSeenKey, seen);
  Future<void> removeOnboardingSeen() => _prefs.remove(_onboardingSeenKey);

  static const String _recentSearchesKey = 'recent_searches';

  /// The user's recent search queries, newest first.
  List<String> getRecentSearches() =>
      _prefs.getStringList(_recentSearchesKey) ?? const [];
  Future<void> setRecentSearches(List<String> queries) =>
      _prefs.setStringList(_recentSearchesKey, queries);
  Future<void> removeRecentSearches() => _prefs.remove(_recentSearchesKey);

  static const String _cartKey = 'cart';
  static const String _preferredPaymentKey = 'preferred_payment_method';

  /// The cart, encoded as JSON by the cart feature.
  String? getCart() => _prefs.getString(_cartKey);
  Future<void> setCart(String json) => _prefs.setString(_cartKey, json);

  /// The payment method id the user picked as their default.
  String? getPreferredPaymentMethod() => _prefs.getString(_preferredPaymentKey);
  Future<void> setPreferredPaymentMethod(String id) =>
      _prefs.setString(_preferredPaymentKey, id);
}
