import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage, reserved for the access and refresh tokens. Anything
/// else belongs in local storage.
class SecureStorage {
  const SecureStorage();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);
  Future<void> setAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);
  Future<void> removeAccessToken() => _storage.delete(key: _accessTokenKey);

  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);
  Future<void> setRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);
  Future<void> removeRefreshToken() => _storage.delete(key: _refreshTokenKey);
}
