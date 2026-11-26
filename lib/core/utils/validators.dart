/// Field-level input checks. Policies that belong to a feature (a password
/// rule, for example) stay in that feature; only the mechanism lives here.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@([\w-]+\.)+[A-Za-z]{2,}$');
  static final RegExp _phone = RegExp(r'^\+?\d{8,15}$');

  static bool isValidEmail(String value) => _email.hasMatch(value.trim());

  /// Digits only, with an optional leading `+`.
  static bool isValidPhone(String value) => _phone.hasMatch(value.trim());

  static bool hasMinLength(String value, int minLength) =>
      value.length >= minLength;

  static bool isNotBlank(String value) => value.trim().isNotEmpty;
}
