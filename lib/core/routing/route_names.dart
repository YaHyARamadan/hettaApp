/// Named-route identifiers, used with `context.goNamed` and `context.pushNamed`.
abstract final class RouteNames {
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String signup = 'signup';
  static const String otp = 'otp';
  static const String home = 'home';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String profile = 'profile';
  static const String search = 'search';
  static const String orderTracking = 'orderTracking';
  static const String addresses = 'addresses';
  static const String payment = 'payment';

  // TODO: add a constant per route as features are built (auth, menu, cart,
  // orders, checkout).
}
