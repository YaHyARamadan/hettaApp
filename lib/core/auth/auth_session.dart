import 'package:flutter/foundation.dart';

/// Whether the user is signed in, and as what. The router listens to it, so
/// signing in or out, or a role change, moves the user to the right place.
/// The Supabase auth repository drives it from Supabase's own auth state.
class AuthSession extends ChangeNotifier {
  AuthSession({
    required bool signedIn,
    String role = customerRole,
    bool shopping = false,
  }) : _isSignedIn = signedIn,
       _role = signedIn ? role : customerRole,
       _shopping = signedIn && shopping;

  static const String customerRole = 'customer';

  bool _isSignedIn;
  bool _isRecovering = false;
  String _role;
  bool _shopping;

  bool get isSignedIn => _isSignedIn;

  /// The account's role as the database names it: customer, admin, manager,
  /// rider, support or merchant.
  String get role => _role;

  void setRole(String role) {
    if (_role == role) return;
    _role = role;
    notifyListeners();
  }

  /// True while a rider uses the app as a customer (the shop, the cart,
  /// their own orders) instead of their rider pages. Riders switch from
  /// their profile, and back from the customer profile.
  bool get isShopping => _shopping;

  void setShopping(bool shopping) {
    if (_shopping == shopping) return;
    _shopping = shopping;
    notifyListeners();
  }

  /// True after the user opened a password reset link, until they have
  /// chosen the new password.
  bool get isRecovering => _isRecovering;

  void markRecovering() {
    if (_isRecovering) return;
    _isRecovering = true;
    notifyListeners();
  }

  void finishRecovery() {
    if (!_isRecovering) return;
    _isRecovering = false;
    notifyListeners();
  }

  void markSignedIn() {
    if (_isSignedIn) return;
    _isSignedIn = true;
    notifyListeners();
  }

  /// True after the app signed the user out because the account is
  /// suspended or banned, until the login page has said so.
  bool _wasBlocked = false;
  bool get wasBlocked => _wasBlocked;

  void markBlocked() => _wasBlocked = true;

  /// Reads and clears [wasBlocked].
  bool takeBlocked() {
    final bool blocked = _wasBlocked;
    _wasBlocked = false;
    return blocked;
  }

  void markSignedOut() {
    if (!_isSignedIn) return;
    _isSignedIn = false;
    _isRecovering = false;
    _role = customerRole;
    _shopping = false;
    notifyListeners();
  }
}
