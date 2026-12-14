import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/utils/search_text.dart';

void main() {
  test('Arabic letter forms, diacritics and case are ignored', () {
    expect(SearchText.matches('احمد', ['أَحمد علي']), isTrue);
    expect(SearchText.matches('مكتبه', ['مكتبة']), isTrue);
    expect(SearchText.matches('MAIL', ['ahmed@mail.com']), isTrue);
  });

  test('Arabic-Indic digits match Latin ones', () {
    expect(SearchText.matches('٠١٠١٢', ['01012345678']), isTrue);
  });

  test('every word must match somewhere', () {
    expect(SearchText.matches('ahmed 4521', ['Ahmed', 'order 4521']), isTrue);
    expect(SearchText.matches('ahmed 9999', ['Ahmed', 'order 4521']), isFalse);
  });

  test('an empty query matches everything', () {
    expect(SearchText.matches('  ', ['anything']), isTrue);
  });
}
