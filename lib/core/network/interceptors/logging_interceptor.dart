import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only logging of requests, responses and errors. It is only added to
/// the client in debug mode, so it is dropped from release builds.
class LoggingInterceptor extends LogInterceptor {
  LoggingInterceptor()
    : super(
        requestHeader: false, // carries the bearer token
        responseHeader: false,
        requestBody: true,
        responseBody: true,
        // debugPrint is throttled and is not flagged by avoid_print.
        logPrint: _log,
      );

  static void _log(Object object) => debugPrint(object.toString());
}
