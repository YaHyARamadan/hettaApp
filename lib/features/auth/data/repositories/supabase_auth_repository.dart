import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Auth on Supabase. Supabase keeps its own tokens, so this drives
/// [AuthSession] from Supabase's auth state instead of storing tokens.
///
/// The flow differs from the REST one: password login signs in directly
/// (the router then skips the OTP page), and the OTP code verifies a new
/// sign-up, which needs "Confirm email" with an OTP email template.
final class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, this._session) {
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

  /// Reads the account's role, so the router sends riders and customer
  /// service to their own pages, and its status: a suspended or banned
  /// account is signed out (migration 0026). Offline, the cached role stays.
  /// Returns false when the account was signed out for its status.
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
        // 42703: no account status on this database yet.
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
      // Keep the role we had; the next sign-in event tries again.
    }
    return true;
  }

  /// The app link the reset email opens. It must also be listed under
  /// Authentication > URL Configuration > Redirect URLs in Supabase.
  static const String recoveryRedirectUrl = 'com.hetta.app://reset-callback';

  final supabase.SupabaseClient _client;
  final AuthSession _session;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) => guardRequest(
    () => supabaseGuard(() async {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (!await _syncRole()) {
        throw const UnauthorizedException(accountBlockedMessage);
      }
      return _toUser(response.user);
    }),
  );

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) => guardRequest(
    () => supabaseGuard(() async {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      return unit;
    }),
  );

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) => guardRequest(
    () => supabaseGuard(() async {
      final response = await _client.auth.verifyOTP(
        email: email,
        token: code,
        type: supabase.OtpType.signup,
      );
      return _toUser(response.user);
    }),
  );

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) =>
      guardRequest(
        () => supabaseGuard(() async {
          await _client.auth.resend(
            type: supabase.OtpType.signup,
            email: email,
          );
          return unit;
        }),
      );

  @override
  Future<Either<Failure, Unit>> changePassword(String newPassword) =>
      guardRequest(
        () => supabaseGuard(() async {
          await _client.auth.updateUser(
            supabase.UserAttributes(password: newPassword),
          );
          return unit;
        }),
      );

  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) =>
      guardRequest(
        () => supabaseGuard(() async {
          await _client.auth.resetPasswordForEmail(
            email,
            redirectTo: recoveryRedirectUrl,
          );
          return unit;
        }),
      );

  @override
  Future<void> refreshAccount() async {
    await _syncRole();
  }

  @override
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
