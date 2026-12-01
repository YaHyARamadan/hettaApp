import 'package:dio/dio.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/core/storage/secure_storage.dart';

/// Adds the bearer token to outgoing requests and, on a 401, refreshes the
/// tokens and retries the request once.
///
/// Extends [QueuedInterceptor] so concurrent 401s refresh one at a time.
///
/// API contract (assumed until the backend confirms it):
/// POST /auth/refresh with {refreshToken} → {accessToken, refreshToken}.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(
    this._secureStorage, {
    required this._refreshDio,
    required this._onSessionExpired,
  });

  final SecureStorage _secureStorage;

  /// A client without this interceptor, so the refresh call and the retry
  /// can't trigger another refresh.
  final Dio _refreshDio;

  /// Called when the session can't be renewed, to sign the user out.
  final Future<void> Function() _onSessionExpired;

  // Spelled out instead of dart:io's HttpHeaders so web builds keep working.
  static const String _authorizationHeader = 'Authorization';
  static const String _retriedKey = 'authRetried';
  static const int _unauthorized = 401;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _secureStorage.getAccessToken();
    // Keeps an Authorization header that the request set itself.
    if (token != null && !options.headers.containsKey(_authorizationHeader)) {
      options.headers[_authorizationHeader] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions request = err.requestOptions;
    if (err.response?.statusCode != _unauthorized ||
        request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final String? newToken = await _freshAccessToken(request);
    if (newToken == null) {
      await _onSessionExpired();
      return handler.next(err);
    }

    request
      ..headers[_authorizationHeader] = 'Bearer $newToken'
      ..extra[_retriedKey] = true;
    try {
      handler.resolve(await _refreshDio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// A token to retry with: the stored one if another request already
  /// refreshed it, otherwise a newly refreshed one. Null when refreshing
  /// isn't possible.
  Future<String?> _freshAccessToken(RequestOptions request) async {
    final String? stored = await _secureStorage.getAccessToken();
    if (stored != null &&
        request.headers[_authorizationHeader] != 'Bearer $stored') {
      return stored;
    }

    final String? refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) return null;
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );
      final Object? accessToken = response.data?['accessToken'];
      final Object? nextRefreshToken = response.data?['refreshToken'];
      if (accessToken is! String || accessToken.isEmpty) return null;
      await _secureStorage.setAccessToken(accessToken);
      if (nextRefreshToken is String && nextRefreshToken.isNotEmpty) {
        await _secureStorage.setRefreshToken(nextRefreshToken);
      }
      return accessToken;
    } on DioException {
      return null;
    }
  }
}
