/// Named-route identifiers, used with `context.goNamed` and `context.pushNamed`.
abstract final class RouteNames {
  static const String splash = 'splash';

  // Onboarding and auth.
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String signup = 'signup';
  static const String otp = 'otp';
  static const String forgotPassword = 'forgotPassword';
  static const String resetPassword = 'resetPassword';

  // Tabs.
  static const String home = 'home';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String profile = 'profile';

  // Shopping.
  static const String search = 'search';
  static const String categoryProducts = 'categoryProducts';
  static const String product = 'product';
  static const String cart = 'cart';
  static const String checkout = 'checkout';
  static const String orderPlaced = 'orderPlaced';

  // Lists reached from the home header and the profile.
  static const String favorites = 'favorites';
  static const String offers = 'offers';
  static const String notifications = 'notifications';

  // Orders and account.
  static const String orderDetails = 'orderDetails';
  static const String orderProblem = 'orderProblem';
  static const String editProfile = 'editProfile';
  static const String addresses = 'addresses';
  static const String admin = 'admin';
  static const String adminProduct = 'adminProduct';
  static const String adminOrder = 'adminOrder';
  static const String rider = 'rider';
  static const String riderOrders = 'riderOrders';
  static const String riderWallet = 'riderWallet';
  static const String riderProfile = 'riderProfile';
  static const String riderOrder = 'riderOrder';
  static const String riderActive = 'riderActive';
  static const String pickPlace = 'pickPlace';
  static const String orderChat = 'orderChat';
  static const String reports = 'reports';
  static const String reportThread = 'reportThread';
  static const String newRequest = 'newRequest';
  static const String myRequests = 'myRequests';
  static const String store = 'store';
  static const String storeDashboard = 'storeDashboard';
  static const String addAddress = 'addAddress';
  static const String payment = 'payment';
  static const String account = 'account';
  static const String partner = 'partner';
}
