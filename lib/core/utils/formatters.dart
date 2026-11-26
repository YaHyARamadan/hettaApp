import 'package:intl/intl.dart';

/// Locale-aware formatting. Callers pass the app's locale so the output
/// follows the app language, not the device language.
abstract final class Formatters {
  /// [symbol] is explicit because the currency is a business decision and is
  /// not tied to the UI locale.
  static String currency(
    num amount, {
    required String locale,
    required String symbol,
    int decimalDigits = 2,
  }) => NumberFormat.currency(
    locale: locale,
    symbol: symbol,
    decimalDigits: decimalDigits,
  ).format(amount);
}
