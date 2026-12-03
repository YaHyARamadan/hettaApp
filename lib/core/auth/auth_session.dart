import 'package:flutter/foundation.dart';

/// Whether the user is signed in. The router listens to it, so signing in or
/// out moves the user to the right place. The Supabase auth repository drives
/// it from Supabase's own auth state.
class AuthSession extends ChangeNotifier {
  AuthSession({required bool signedIn}) : _isSignedIn = signedIn;

  bool _isSignedIn;
  bool _isRecovering = false;

  bool get isSignedIn => _isSignedIn;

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

  void markSignedOut() {
    if (!_isSignedIn) return;
    _isSignedIn = false;
    _isRecovering = false;
    notifyListeners();
  }
}
