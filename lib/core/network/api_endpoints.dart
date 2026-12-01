/// Relative API paths, appended to the base URL defined on the API client.
/// Add one constant per endpoint as features are built.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String home = '/home';
}
