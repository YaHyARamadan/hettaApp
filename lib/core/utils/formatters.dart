import 'package:intl/intl.dart';

abstract final class Formatters {
  static String formatCurrency(num amount, String languageCode) {
    final bool isArabic = languageCode.toLowerCase().startsWith('ar');
    final int decimalDigits = amount % 1 == 0 ? 0 : 2;
    final String amountText = NumberFormat(
      '#,##0${decimalDigits == 0 ? '' : '.${'0' * decimalDigits}'}',
      'en_US',
    ).format(amount);
    return isArabic ? '$amountText ج.م' : 'EGP $amountText';
  }

  /// A date and time that reads the same in every language: digits stay
  /// Latin, like prices, and the time is 24-hour.
  static String formatDateTime(DateTime date) =>
      DateFormat('dd/MM/yyyy • HH:mm', 'en_US').format(date);

  /// Prices are stored in piasters (1/100 EGP) to avoid floating point.
  static String formatPiasters(int piasters, String languageCode) =>
      formatCurrency(piasters / 100, languageCode);

  /// A number without a needless ".0": 1 -> "1", 1.5 -> "1.5".
  static String plainNumber(num value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  /// Piasters as pounds for a text field to edit: "100", "12.50".
  static String egpField(int piasters) =>
      (piasters / 100).toStringAsFixed(piasters % 100 == 0 ? 0 : 2);

  /// Piasters from what someone typed in pounds ("12", "12.5", "12,5",
  /// Arabic digits too); null when it is not a number.
  static int? parseEgp(String text) {
    final double? egp = parseNumber(text);
    return egp == null ? null : (egp * 100).round();
  }

  /// [text] with Arabic digits (٠١٢…) written as Latin ones (012…), as
  /// phone numbers and amounts are stored.
  static String latinDigits(String text) {
    const String arabic = '٠١٢٣٤٥٦٧٨٩';
    final StringBuffer out = StringBuffer();
    for (final int rune in text.runes) {
      final String char = String.fromCharCode(rune);
      final int index = arabic.indexOf(char);
      out.write(index >= 0 ? '$index' : char);
    }
    return out.toString();
  }

  /// A number as someone typed it: Arabic digits and a comma or Arabic
  /// decimal mark are read too. Null when it is not a number.
  static double? parseNumber(String text) {
    final String digits = latinDigits(text.trim())
        .replaceAll(',', '.')
        .replaceAll('٫', '.');
    final double? value = double.tryParse(digits);
    return value == null || value.isNaN || value.isInfinite ? null : value;
  }
}
