import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/routing/main_shell.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/catalog/presentation/store/store_screen.dart';
import 'package:hetta/features/chat/presentation/chat/chat_screen.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/store_dashboard_screen.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/report_thread_screen.dart';
import 'package:hetta/features/reports/presentation/reports/reports_screen.dart';
import 'package:hetta/features/requests/presentation/my_requests/my_requests_screen.dart';
import 'package:hetta/features/requests/presentation/new_request/new_request_screen.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/admin_dashboard_screen.dart';
import 'package:hetta/features/admin/presentation/product_editor/product_editor_screen.dart';
import 'package:hetta/features/rider/presentation/rider_home/rider_home_screen.dart';
import 'package:hetta/features/addresses/presentation/add_address/add_address_screen.dart';
import 'package:hetta/features/addresses/presentation/addresses/addresses_screen.dart';
import 'package:hetta/features/addresses/presentation/pick_place/pick_place_screen.dart';
import 'package:hetta/features/auth/presentation/forgot_password/forgot_password_screen.dart';
import 'package:hetta/features/auth/presentation/login/login_screen.dart';
import 'package:hetta/features/auth/presentation/reset_password/reset_password_screen.dart';
import 'package:hetta/features/auth/presentation/otp/otp_screen.dart';
import 'package:hetta/features/splash/presentation/splash/splash_screen.dart';
import 'package:hetta/features/auth/presentation/signup/signup_screen.dart';
import 'package:hetta/features/cart/presentation/cart/cart_screen.dart';
import 'package:hetta/features/catalog/presentation/categories/categories_screen.dart';
import 'package:hetta/features/catalog/presentation/category_products/category_products_screen.dart';
import 'package:hetta/features/catalog/presentation/product_details/product_details_screen.dart';
import 'package:hetta/features/checkout/presentation/checkout/checkout_screen.dart';
import 'package:hetta/features/checkout/presentation/order_placed/order_placed_screen.dart';
import 'package:hetta/features/favorites/presentation/favorites/favorites_screen.dart';
import 'package:hetta/features/home/presentation/home/home_screen.dart';
import 'package:hetta/features/notifications/presentation/notifications/notifications_screen.dart';
import 'package:hetta/features/offers/presentation/offers/offers_screen.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/onboarding_screen.dart';
import 'package:hetta/features/orders/presentation/order_details/order_details_screen.dart';
import 'package:hetta/features/orders/presentation/order_tracking/order_tracking_screen.dart';
import 'package:hetta/features/orders/presentation/orders/orders_screen.dart';
import 'package:hetta/features/payment/presentation/payment/payment_screen.dart';
import 'package:hetta/features/profile/presentation/edit_profile/edit_profile_screen.dart';
import 'package:hetta/features/profile/presentation/profile/profile_screen.dart';
import 'package:hetta/features/search/presentation/search/search_screen.dart';

/// Where [location] should go instead, or null to stay. Pages before
/// onboarding go to onboarding; signed-out users only see the auth pages;
/// signed-in users never see the auth pages or onboarding again.
String? authRedirect(
  String location, {
  required bool onboardingSeen,
  required bool signedIn,
  bool recovering = false,
}) {
  if (location == _splashPath) return null;
  if (!onboardingSeen) {
    return location == _onboardingPath ? null : _onboardingPath;
  }
  final bool onAuthPage = _authPaths.contains(location);
  if (signedIn && recovering) {
    return location == _resetPath ? null : _resetPath;
  }
  if (!signedIn) return onAuthPage ? null : _loginPath;
  return onAuthPage || location == _onboardingPath ? _homePath : null;
}

/// Builds the app router. Local storage is initialized before `runApp`, so
/// the redirect can read it synchronously. The router re-checks the redirect
/// whenever [session] changes.
///
/// The four tabs live in the shell and keep the bottom navigation; the
/// purchase flow (product, cart, checkout, order placed) is full screen.
GoRouter createAppRouter(
  LocalStorage localStorage,
  AuthSession session, {
  bool showSplash = true,
}) => GoRouter(
  initialLocation: showSplash ? _splashPath : _homePath,
  refreshListenable: session,
  redirect: (context, state) => authRedirect(
    state.matchedLocation,
    onboardingSeen: localStorage.getOnboardingSeen(),
    signedIn: session.isSignedIn,
    recovering: session.isRecovering,
  ),
  routes: [
    GoRoute(
      path: _splashPath,
      name: RouteNames.splash,
      builder: (context, state) => const SplashScreen(),
    ),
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
      path: _forgotPath,
      name: RouteNames.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: _resetPath,
      name: RouteNames.resetPassword,
      builder: (context, state) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: _otpPath,
      name: RouteNames.otp,
      builder: (context, state) => OtpScreen(email: state.extra as String?),
    ),
    GoRoute(
      path: '/product/:productId',
      name: RouteNames.product,
      builder: (context, state) =>
          ProductDetailsScreen(productId: state.pathParameters['productId']!),
    ),
    GoRoute(
      path: '/admin',
      name: RouteNames.admin,
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/product',
      name: RouteNames.adminProduct,
      builder: (context, state) =>
          ProductEditorScreen(product: state.extra as ManagedProduct?),
    ),
    GoRoute(
      path: '/store/:storeId',
      name: RouteNames.store,
      builder: (context, state) =>
          StoreScreen(storeId: state.pathParameters['storeId']!),
    ),
    GoRoute(
      path: '/store-dashboard',
      name: RouteNames.storeDashboard,
      builder: (context, state) => const StoreDashboardScreen(),
    ),
    GoRoute(
      path: '/reports',
      name: RouteNames.reports,
      builder: (context, state) => const ReportsScreen(),
    ),
    GoRoute(
      path: '/reports/:reportId',
      name: RouteNames.reportThread,
      builder: (context, state) => ReportThreadScreen(
        reportId: state.pathParameters['reportId']!,
        report: state.extra as Report?,
      ),
    ),
    GoRoute(
      path: '/request/new',
      name: RouteNames.newRequest,
      builder: (context, state) =>
          NewRequestScreen(place: state.extra as PartnerPlace?),
    ),
    GoRoute(
      path: '/requests',
      name: RouteNames.myRequests,
      builder: (context, state) => const MyRequestsScreen(),
    ),
    GoRoute(
      path: '/chat/:orderId',
      name: RouteNames.orderChat,
      builder: (context, state) =>
          ChatScreen(orderId: state.pathParameters['orderId']!),
    ),
    GoRoute(
      path: '/pick-place',
      name: RouteNames.pickPlace,
      builder: (context, state) => const PickPlaceScreen(),
    ),
    GoRoute(
      path: '/rider',
      name: RouteNames.rider,
      builder: (context, state) => const RiderHomeScreen(),
    ),
    GoRoute(
      path: '/favorites',
      name: RouteNames.favorites,
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: '/offers',
      name: RouteNames.offers,
      builder: (context, state) => const OffersScreen(),
    ),
    GoRoute(
      path: '/notifications',
      name: RouteNames.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/cart',
      name: RouteNames.cart,
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      name: RouteNames.checkout,
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/order-placed/:orderId',
      name: RouteNames.orderPlaced,
      builder: (context, state) =>
          OrderPlacedScreen(orderId: state.pathParameters['orderId']!),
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
              routes: [
                GoRoute(
                  path: 'search',
                  name: RouteNames.search,
                  builder: (context, state) => const SearchScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/categories',
              name: RouteNames.categories,
              builder: (context, state) => const CategoriesScreen(),
              routes: [
                GoRoute(
                  path: ':categoryId',
                  name: RouteNames.categoryProducts,
                  builder: (context, state) => CategoryProductsScreen(
                    categoryId: state.pathParameters['categoryId']!,
                    title: state.extra as String?,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              name: RouteNames.orders,
              builder: (context, state) => const OrdersScreen(),
              routes: [
                GoRoute(
                  path: 'details/:orderId',
                  name: RouteNames.orderDetails,
                  builder: (context, state) => OrderDetailsScreen(
                    orderId: state.pathParameters['orderId']!,
                  ),
                ),
                GoRoute(
                  path: 'tracking/:orderId',
                  name: RouteNames.orderTracking,
                  builder: (context, state) => OrderTrackingScreen(
                    orderId: state.pathParameters['orderId']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: RouteNames.profile,
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: RouteNames.editProfile,
                  builder: (context, state) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'addresses',
                  name: RouteNames.addresses,
                  builder: (context, state) => const AddressesScreen(),
                  routes: [
                    GoRoute(
                      path: 'add',
                      name: RouteNames.addAddress,
                      builder: (context, state) => const AddAddressScreen(),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'payment',
                  name: RouteNames.payment,
                  builder: (context, state) => const PaymentScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

const String _splashPath = '/splash';
const String _onboardingPath = '/onboarding';
const String _loginPath = '/login';
const String _signupPath = '/signup';
const String _otpPath = '/otp';
const String _forgotPath = '/forgot-password';
const String _resetPath = '/reset-password';
const String _homePath = '/';
const Set<String> _authPaths = {_loginPath, _signupPath, _otpPath, _forgotPath};
