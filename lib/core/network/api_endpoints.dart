/// Relative API paths, appended to the base URL defined on the API client.
/// Add one constant per endpoint as features are built.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh';
  static const String resendOtp = '/auth/resend-otp';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String favorites = '/favorites';
  static String favorite(String productId) => '/favorites/$productId';
  static const String offers = '/offers';
  static const String notifications = '/notifications';
  static const String addresses = '/addresses';
  static const String paymentMethods = '/payment-methods';
  static const String orders = '/orders';
  static String order(String orderId) => '/orders/$orderId';
  static String orderRating(String orderId) => '/orders/$orderId/rating';
  static String orderTracking(String orderId) => '/orders/$orderId/tracking';
  static const String searchSuggestions = '/search/suggestions';
  static const String searchProducts = '/search';
}
