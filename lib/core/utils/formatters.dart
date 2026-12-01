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
}
