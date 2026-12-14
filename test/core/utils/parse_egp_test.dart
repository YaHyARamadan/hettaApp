import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/utils/formatters.dart';

void main() {
  test('pounds become piasters in every way people type them', () {
    expect(Formatters.parseEgp('12'), 1200);
    expect(Formatters.parseEgp(' 12.5 '), 1250);
    expect(Formatters.parseEgp('12,5'), 1250);
    expect(Formatters.parseEgp('١٢٫٥'), 1250);
    expect(Formatters.parseEgp('abc'), isNull);
    expect(Formatters.parseEgp(''), isNull);
  });
}
