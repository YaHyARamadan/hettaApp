import 'package:hetta/core/storage/secure_storage.dart';

/// In-memory [SecureStorage] for tests, with the tokens exposed for asserts.
final class MemorySecureStorage extends SecureStorage {
  MemorySecureStorage();

  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<void> setAccessToken(String token) async => accessToken = token;

  @override
  Future<void> removeAccessToken() async => accessToken = null;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> setRefreshToken(String token) async => refreshToken = token;

  @override
  Future<void> removeRefreshToken() async => refreshToken = null;
}
