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
      for (final String location in ['/', '/orders', '/payment']) {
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

  group('staff that do not shop', () {
    test('a rider lands on the rider dashboard, never on shop pages', () {
      for (final String location in [
        '/',
        '/categories',
        '/categories/burgers',
        '/cart',
        '/checkout',
        '/orders',
        '/offers',
      ]) {
        expect(
          authRedirect(
            location,
            onboardingSeen: true,
            signedIn: true,
            role: 'rider',
          ),
          '/rider',
          reason: location,
        );
      }
      expect(
        authRedirect(
          '/login',
          onboardingSeen: true,
          signedIn: true,
          role: 'rider',
        ),
        '/rider',
      );
    });

    test('a rider keeps their own pages', () {
      for (final String location in [
        '/rider',
        '/chat/12',
        '/account',
        '/edit-profile',
        '/notifications',
        '/reports',
      ]) {
        expect(
          authRedirect(
            location,
            onboardingSeen: true,
            signedIn: true,
            role: 'rider',
          ),
          isNull,
          reason: location,
        );
      }
    });

    test('a rider using the app as a customer shops like one', () {
      for (final String location in ['/', '/cart', '/checkout', '/rider']) {
        expect(
          authRedirect(
            location,
            onboardingSeen: true,
            signedIn: true,
            role: 'rider',
            shopping: true,
          ),
          isNull,
          reason: location,
        );
      }
      expect(
        authRedirect(
          '/login',
          onboardingSeen: true,
          signedIn: true,
          role: 'rider',
          shopping: true,
        ),
        '/',
      );
      // Shopping is the rider's only: other staff still land on their desk.
      expect(
        authRedirect(
          '/',
          onboardingSeen: true,
          signedIn: true,
          role: 'support',
          shopping: true,
        ),
        '/reports',
      );
    });

    test("a rider's account page is their Account tab", () {
      expect(
        authRedirect(
          '/profile',
          onboardingSeen: true,
          signedIn: true,
          role: 'rider',
        ),
        '/rider/profile',
      );
      expect(
        authRedirect(
          '/profile',
          onboardingSeen: true,
          signedIn: true,
          role: 'rider',
          shopping: true,
        ),
        isNull,
      );
    });

    test('customer service lands on the reports desk', () {
      expect(
        authRedirect(
          '/',
          onboardingSeen: true,
          signedIn: true,
          role: 'support',
        ),
        '/reports',
      );
      expect(
        authRedirect(
          '/reports/7',
          onboardingSeen: true,
          signedIn: true,
          role: 'support',
        ),
        isNull,
      );
    });

    test('admins, managers and stores keep the shop', () {
      for (final String role in ['admin', 'manager', 'merchant', 'customer']) {
        expect(
          authRedirect('/', onboardingSeen: true, signedIn: true, role: role),
          isNull,
          reason: role,
        );
      }
    });

    test('only admins and managers open the dashboard', () {
      for (final String location in ['/admin', '/admin/order/12345']) {
        for (final String role in ['admin', 'manager']) {
          expect(
            authRedirect(
              location,
              onboardingSeen: true,
              signedIn: true,
              role: role,
            ),
            isNull,
            reason: '$role $location',
          );
        }
        expect(
          authRedirect(
            location,
            onboardingSeen: true,
            signedIn: true,
            role: 'customer',
          ),
          '/',
        );
        expect(
          authRedirect(
            location,
            onboardingSeen: true,
            signedIn: true,
            role: 'rider',
          ),
          '/rider',
        );
      }
      // A page whose name only starts like it is not the dashboard.
      expect(
        authRedirect(
          '/administration',
          onboardingSeen: true,
          signedIn: true,
          role: 'customer',
        ),
        isNull,
      );
    });

    test('the store dashboard is not mistaken for a store page', () {
      expect(
        authRedirect(
          '/store-dashboard',
          onboardingSeen: true,
          signedIn: true,
          role: 'rider',
        ),
        isNull,
      );
    });
  });
}
