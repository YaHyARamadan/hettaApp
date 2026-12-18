import 'dart:async';

import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class AuthService {
  AuthService(this._client, this._session) {
    _client.auth.onAuthStateChange.listen((supabase.AuthState state) {
      if (state.event == supabase.AuthChangeEvent.passwordRecovery) {
        _session.markRecovering();
      }
      if (state.session == null) {
        _session.markSignedOut();
      } else {
        _session.markSignedIn();
        unawaited(_syncRole());
      }
    });
  }

  static const String recoveryRedirectUrl = 'com.hetta.app://reset-callback';

  final supabase.SupabaseClient _client;
  final AuthSession _session;

  Future<bool> _syncRole() async {
    final String? id = _client.auth.currentUser?.id;
    if (id == null) return true;
    try {
      Map<String, dynamic>? row;
      try {
        row = await _client
            .from('profiles')
            .select('role, account_status')
            .eq('id', id)
            .maybeSingle();
      } on supabase.PostgrestException catch (error) {
        if (error.code != '42703') rethrow;
        row = await _client
            .from('profiles')
            .select('role')
            .eq('id', id)
            .maybeSingle();
      }
      if (_client.auth.currentUser?.id != id) return true;
      if ('${row?['account_status'] ?? 'active'}' != 'active') {
        _session.markBlocked();
        await _client.auth.signOut();
        return false;
      }
      _session.setRole('${row?['role'] ?? AuthSession.customerRole}');
    } on Object {
      // Keep the cached role; the next sign-in event tries again.
    }
    return true;
  }

  Future<User> login({required String email, required String password}) =>
      supabaseGuard(() async {
        final response = await _client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        if (!await _syncRole()) {
          throw const UnauthorizedFailure(accountBlockedMessage);
        }
        return _toUser(response.user);
      });

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => supabaseGuard(() async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  });

  Future<User> verifyOtp({required String email, required String code}) =>
      supabaseGuard(() async {
        final response = await _client.auth.verifyOTP(
          email: email,
          token: code,
          type: supabase.OtpType.signup,
        );
        return _toUser(response.user);
      });

  Future<void> resendOtp({required String email}) => supabaseGuard(
    () => _client.auth.resend(type: supabase.OtpType.signup, email: email),
  );

  Future<void> changePassword(String newPassword) => supabaseGuard(
    () => _client.auth.updateUser(
      supabase.UserAttributes(password: newPassword),
    ),
  );

  Future<void> requestPasswordReset(String email) => supabaseGuard(
    () => _client.auth.resetPasswordForEmail(
      email,
      redirectTo: recoveryRedirectUrl,
    ),
  );

  Future<void> refreshAccount() async {
    await _syncRole();
  }

  Future<void> logout() async {
    await _client.auth.signOut();
    _session.markSignedOut();
  }

  static User _toUser(supabase.User? user) {
    if (user == null) throw const FormatException('Supabase returned no user.');
    return User(
      id: user.id,
      name: '${user.userMetadata?['full_name'] ?? ''}',
      email: user.email ?? '',
    );
  }
}
