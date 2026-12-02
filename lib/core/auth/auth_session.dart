import 'package:flutter/foundation.dart';
import 'package:hetta/core/storage/secure_storage.dart';

/// Whether the user has a verified session. The router listens to it, so
/// signing in or out moves the user to the right place.
///
/// A session starts only after the OTP step; login alone doesn't sign in.
class AuthSession extends ChangeNotifier {
  AuthSession(this._secureStorage, {required bool signedIn})
    : _isSignedIn = signedIn;

  final SecureStorage _secureStorage;
  // Named apart from the `signedIn` parameter on purpose: the public
  // constructor keeps a readable named argument.
  bool _isSignedIn;

  bool get isSignedIn => _isSignedIn;

  void markSignedIn() {
    if (_isSignedIn) return;
    _isSignedIn = true;
    notifyListeners();
  }

  /// Ends the session without touching stored tokens, for a backend that
  /// manages its own tokens (Supabase).
  void markSignedOut() {
    if (!_isSignedIn) return;
    _isSignedIn = false;
    notifyListeners();
  }

  /// Clears the tokens and ends the session.
  Future<void> signOut() async {
    await _secureStorage.removeAccessToken();
    await _secureStorage.removeRefreshToken();
    if (!_isSignedIn) return;
    _isSignedIn = false;
    notifyListeners();
  }
}
