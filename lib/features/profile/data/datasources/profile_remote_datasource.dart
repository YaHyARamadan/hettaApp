import 'dart:typed_data';

import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, SupabaseClient;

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

  /// Stores [bytes] as the profile photo and returns its URL.
  Future<String> changeAvatar(Uint8List bytes, {required String extension});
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
        .select('full_name,phone,avatar_url,is_plus,role')
        .eq('id', user.id)
        .maybeSingle();
    return UserProfile(
      id: user.id,
      fullName: '${row?['full_name'] ?? ''}',
      email: user.email ?? '',
      phone: '${row?['phone'] ?? ''}',
      avatarUrl: '${row?['avatar_url'] ?? ''}',
      isPlus: row?['is_plus'] == true,
      role: UserRole.parse(row?['role']),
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

  /// Photos live in the public `avatars` bucket under the user's own folder
  /// (storage policies allow nothing else).
  @override
  Future<String> changeAvatar(Uint8List bytes, {required String extension}) =>
      supabaseGuard(() async {
        final user = _client.auth.currentUser;
        if (user == null) throw const UnauthorizedException('Not signed in.');
        final String path = '${user.id}/avatar.$extension';
        await _client.storage
            .from('avatars')
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                upsert: true,
                contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
              ),
            );
        // A new query string, so the old photo is not served from a cache.
        final String url =
            '${_client.storage.from('avatars').getPublicUrl(path)}'
            '?v=${DateTime.now().millisecondsSinceEpoch}';
        await _client
            .from('profiles')
            .update({'avatar_url': url})
            .eq('id', user.id);
        return url;
      });
}
