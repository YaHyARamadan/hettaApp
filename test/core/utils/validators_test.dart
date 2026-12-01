import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/utils/validators.dart';

void main() {
  group('validateEmail', () {
    final List<String> valid = [
      'a+b@sub.domain.co',
      'user_name@example.co.uk',
      'user-name@long-domain.travel',
      '\u200Ftest@example.com',
    ];
    final List<String> invalid = [
      'a..b@x.com',
      '.a@x.com',
      'a@x',
      'a@x.c',
      'a b@x.com',
    ];

    for (final String email in valid) {
      test('accepts $email', () {
        expect(Validators.validateEmail(email), isNull);
      });
    }
    for (final String email in invalid) {
      test('rejects $email', () {
        expect(Validators.validateEmail(email), ValidationError.invalidEmail);
      });
    }

    test('rejects an email longer than 254 characters', () {
      final String email = '${'a' * 245}@example.com';
      expect(Validators.validateEmail(email), ValidationError.tooLong);
    });

    test('normalizes email before sending it to validation', () {
      expect(
        Validators.normalizeEmail('  TEST@Example.COM\u200F'),
        'test@example.com',
      );
    });
  });

  group('Egyptian phones', () {
    final List<(String, String)> valid = [
      ('01012345678', '+201012345678'),
      ('٠١٠١٢٣٤٥٦٧٨', '+201012345678'),
      ('+20 1012345678', '+201012345678'),
      ('0020 1012345678', '+201012345678'),
    ];

    for (final (String input, String expected) in valid) {
      test('normalizes $input', () {
        expect(Validators.normalizeEgyptPhone(input), expected);
        expect(Validators.validateEgyptPhone(input), isNull);
      });
    }

    for (final String input in ['01312345678', '0101234567', '+201312345678']) {
      test('rejects $input', () {
        expect(Validators.normalizeEgyptPhone(input), isNull);
        expect(
          Validators.validateEgyptPhone(input),
          ValidationError.invalidPhone,
        );
      });
    }
  });
}
