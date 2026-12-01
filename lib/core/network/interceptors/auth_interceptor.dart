import 'package:dio/dio.dart';
import 'package:hetta/core/storage/secure_storage.dart';

/// Adds the bearer token to outgoing requests.
///
/// Extends [QueuedInterceptor] so that the token refresh added later runs once
/// at a time instead of once per concurrent request.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._secureStorage);

  final SecureStorage _secureStorage;

  // Spelled out instead of dart:io's HttpHeaders so web builds keep working.
  static const String _authorizationHeader = 'Authorization';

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
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // TODO(auth): on 401, refresh the access token with the refresh token,
    // retry the original request once, and sign out if the refresh fails.
    handler.next(err);
  }
}
