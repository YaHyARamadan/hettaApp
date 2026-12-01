import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/utils/formatters.dart';

void main() {
  test('formats whole and decimal English EGP amounts', () {
    expect(Formatters.formatCurrency(20, 'en'), 'EGP 20');
    expect(Formatters.formatCurrency(125.5, 'en'), 'EGP 125.50');
  });

  test('formats Arabic EGP amounts', () {
    final String whole = Formatters.formatCurrency(125, 'ar');
    final String decimal = Formatters.formatCurrency(125.5, 'ar');
    expect(whole, '125 ج.م');
    expect(decimal, '125.50 ج.م');
    expect(RegExp(r'[٠-٩]').hasMatch('$whole$decimal'), isFalse);
  });
}
