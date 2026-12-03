import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// The signed-in user's profile.
///
/// API contract: GET /profile → {id, fullName, email, phone, avatarUrl};
/// PUT /profile with {fullName, phone} → the same shape.
abstract interface class ProfileRemoteDataSource {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  });
}

/// The profile row (created by the sign-up trigger) plus the account email.
final class ProfileSupabaseDataSource implements ProfileRemoteDataSource {
  const ProfileSupabaseDataSource(this._client);

  final SupabaseClient _client;

  Future<UserProfile> _read() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const UnauthorizedException('Not signed in.');
    final Map<String, dynamic>? row = await _client
        .from('profiles')
        .select('full_name,phone,avatar_url')
        .eq('id', user.id)
        .maybeSingle();
    return UserProfile(
      id: user.id,
      fullName: '${row?['full_name'] ?? ''}',
      email: user.email ?? '',
      phone: '${row?['phone'] ?? ''}',
      avatarUrl: '${row?['avatar_url'] ?? ''}',
    );
  }

  @override
  Future<UserProfile> getProfile() => supabaseGuard(_read);

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  }) => supabaseGuard(() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const UnauthorizedException('Not signed in.');
    await _client
        .from('profiles')
        .update({'full_name': fullName, 'phone': phone})
        .eq('id', user.id);
    return _read();
  });
}
