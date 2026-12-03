import 'dart:typed_data';

import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/data/datasources/profile_remote_datasource.dart';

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

  @override
  Future<String> changeAvatar(
    Uint8List bytes, {
    required String extension,
  }) async {
    await Future<void>.delayed(delay);
    final String url = 'https://example.test/avatar.$extension';
    _profile = _profile.copyWith(avatarUrl: url);
    return url;
  }
}
