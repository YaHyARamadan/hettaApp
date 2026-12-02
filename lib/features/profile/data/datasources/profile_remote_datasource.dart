import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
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

UserProfile _fromJson(Map<String, dynamic> json) => UserProfile(
  id: '${json['id'] ?? ''}',
  fullName: '${json['fullName'] ?? ''}',
  email: '${json['email'] ?? ''}',
  phone: '${json['phone'] ?? ''}',
  avatarUrl: '${json['avatarUrl'] ?? ''}',
);

final class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfile> getProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.profile,
    );
    final Map<String, dynamic>? json = response.data;
    if (json == null) throw const FormatException('Profile response is empty.');
    return _fromJson(json);
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      ApiEndpoints.profile,
      data: {'fullName': fullName, 'phone': phone},
    );
    final Map<String, dynamic>? json = response.data;
    if (json == null) throw const FormatException('Profile response is empty.');
    return _fromJson(json);
  }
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

/// Dev-only profile, kept in memory so an edit survives navigation.
final class ProfileMockDataSource implements ProfileRemoteDataSource {
  ProfileMockDataSource({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  UserProfile _profile = const UserProfile(
    id: 'mock-user-id',
    fullName: 'Yahya Ramadan',
    email: 'yahyaramadan@gmail.com',
    phone: '01012345678',
    avatarUrl: 'assets/images/profile.png',
  );

  @override
  Future<UserProfile> getProfile() async {
    await Future<void>.delayed(delay);
    return _profile;
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    await Future<void>.delayed(delay);
    return _profile = _profile.copyWith(fullName: fullName, phone: phone);
  }
}
