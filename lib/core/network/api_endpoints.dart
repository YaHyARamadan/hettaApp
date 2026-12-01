/// Relative API paths, appended to the base URL defined on the API client.
/// Add one constant per endpoint as features are built.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh';
  static const String resendOtp = '/auth/resend-otp';
  static const String home = '/home';
  static const String addresses = '/addresses';
  static const String paymentMethods = '/payment-methods';
  static const String confirmPayment = '/payments/confirm';
  static String orderTracking(String orderId) => '/orders/$orderId/tracking';
  static const String searchSuggestions = '/search/suggestions';
  static const String searchProducts = '/search';
}
