import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only logging that never prints credentials or bearer tokens.
class LoggingInterceptor extends Interceptor {
  static const String _redacted = '[REDACTED]';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint(
      '→ ${options.method} ${options.uri} '
      'headers=${_redactHeaders(options.headers)} '
      'body=${_redact(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    debugPrint(
      '← ${response.statusCode} ${response.requestOptions.uri} '
      'body=${_redact(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '× ${err.requestOptions.method} ${err.requestOptions.uri} '
      'body=${_redact(err.response?.data)} '
      'message=${err.message}',
    );
    handler.next(err);
  }

  static Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) => {
    for (final MapEntry<String, dynamic> entry in headers.entries)
      entry.key: _isSensitiveKey(entry.key) ? _redacted : _redact(entry.value),
  };

  static Object? _redact(Object? value) {
    if (value is Map) {
      return {
        for (final MapEntry<dynamic, dynamic> entry in value.entries)
          '${entry.key}': _isSensitiveKey('${entry.key}')
              ? _redacted
              : _redact(entry.value),
      };
    }
    if (value is Iterable) return value.map(_redact).toList();
    return value;
  }

  static bool _isSensitiveKey(String key) {
    final String normalized = key.toLowerCase();
    return normalized == 'password' ||
        normalized == 'accesstoken' ||
        normalized == 'refreshtoken' ||
        normalized == 'authorization';
  }
}
