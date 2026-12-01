import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/main_shell.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/auth/presentation/screens/login_screen.dart';
import 'package:hetta/features/auth/presentation/screens/otp_screen.dart';
import 'package:hetta/features/auth/presentation/screens/signup_screen.dart';
import 'package:hetta/features/categories/presentation/screens/categories_placeholder_screen.dart';
import 'package:hetta/features/home/presentation/screens/home_screen.dart';
import 'package:hetta/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:hetta/features/orders/presentation/screens/orders_placeholder_screen.dart';
import 'package:hetta/features/profile/presentation/screens/profile_placeholder_screen.dart';

/// Builds the app router. Local storage is initialized before `runApp`, so
/// the initial location can be selected synchronously.
GoRouter createAppRouter(
  LocalStorage localStorage, {
  required bool hasAccessToken,
}) => GoRouter(
  initialLocation: !localStorage.getOnboardingSeen()
      ? _onboardingPath
      : hasAccessToken
      ? _homePath
      : _loginPath,
  // TODO(auth): add a top-level redirect once the auth state exists.
  routes: [
    GoRoute(
      path: _onboardingPath,
      name: RouteNames.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: _loginPath,
      name: RouteNames.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: _signupPath,
      name: RouteNames.signup,
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: _otpPath,
      name: RouteNames.otp,
      builder: (context, state) => OtpScreen(email: state.extra as String?),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: _homePath,
              name: RouteNames.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: _categoriesPath,
              name: RouteNames.categories,
              builder: (context, state) => const CategoriesPlaceholderScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: _ordersPath,
              name: RouteNames.orders,
              builder: (context, state) => const OrdersPlaceholderScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: _profilePath,
              name: RouteNames.profile,
              builder: (context, state) => const ProfilePlaceholderScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

const String _onboardingPath = '/onboarding';
const String _loginPath = '/login';
const String _signupPath = '/signup';
const String _otpPath = '/otp';
const String _homePath = '/';
const String _categoriesPath = '/categories';
const String _ordersPath = '/orders';
const String _profilePath = '/profile';
