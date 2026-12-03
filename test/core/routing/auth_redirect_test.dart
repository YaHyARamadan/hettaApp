import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/routing/app_router.dart';

void main() {
  group('before onboarding', () {
    test('sends every page to the onboarding', () {
      expect(
        authRedirect('/', onboardingSeen: false, signedIn: false),
        '/onboarding',
      );
      expect(
        authRedirect('/login', onboardingSeen: false, signedIn: false),
        '/onboarding',
      );
    });

    test('stays on the onboarding', () {
      expect(
        authRedirect('/onboarding', onboardingSeen: false, signedIn: false),
        isNull,
      );
    });
  });

  group('signed out', () {
    test('sends app pages to login', () {
      for (final String location in ['/', '/orders', '/profile/payment']) {
        expect(
          authRedirect(location, onboardingSeen: true, signedIn: false),
          '/login',
          reason: location,
        );
      }
    });

    test('allows the auth pages, including the OTP step', () {
      for (final String location in ['/login', '/signup', '/otp']) {
        expect(
          authRedirect(location, onboardingSeen: true, signedIn: false),
          isNull,
          reason: location,
        );
      }
    });
  });

  group('signed in', () {
    test('leaves the auth pages and the onboarding for home', () {
      for (final String location in [
        '/login',
        '/signup',
        '/otp',
        '/onboarding',
      ]) {
        expect(
          authRedirect(location, onboardingSeen: true, signedIn: true),
          '/',
          reason: location,
        );
      }
    });

    test('allows app pages', () {
      for (final String location in ['/', '/search', '/orders/tracking/1']) {
        expect(
          authRedirect(location, onboardingSeen: true, signedIn: true),
          isNull,
          reason: location,
        );
      }
    });
  });

  group('opening a password reset link', () {
    test('sends the signed-in user to choose a new password', () {
      expect(
        authRedirect(
          '/',
          onboardingSeen: true,
          signedIn: true,
          recovering: true,
        ),
        '/reset-password',
      );
      expect(
        authRedirect(
          '/reset-password',
          onboardingSeen: true,
          signedIn: true,
          recovering: true,
        ),
        isNull,
      );
    });

    test('lets a signed-out user ask for the link', () {
      expect(
        authRedirect('/forgot-password', onboardingSeen: true, signedIn: false),
        isNull,
      );
    });
  });
}
