import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';

void main() {
  test(
    'an unconfirmed sign-up goes to the code page, not "wrong password"',
    () {
      expect(
        isEmailNotConfirmed(const UnauthorizedFailure('Email not confirmed')),
        isTrue,
      );
      expect(
        isEmailNotConfirmed(
          const UnauthorizedFailure('Invalid login credentials'),
        ),
        isFalse,
      );
      expect(
        isEmailNotConfirmed(const ServerFailure('Email not confirmed')),
        isFalse,
      );
    },
  );
}
