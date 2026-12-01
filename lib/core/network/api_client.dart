import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/network/interceptors/auth_interceptor.dart';
import 'package:hetta/core/network/interceptors/logging_interceptor.dart';
import 'package:hetta/core/storage/secure_storage.dart';

/// The app's HTTP client. Data sources call this instead of Dio directly, so
/// a failed request surfaces as an [AppException] rather than a
/// [DioException].
class ApiClient {
  ApiClient({
    required SecureStorage secureStorage,
    required Future<void> Function() onSessionExpired,
    Dio? dio,
  }) : _dio = dio ?? Dio(_baseOptions) {
    // Logging goes last so it sees the final request.
    _dio.interceptors.addAll([
      AuthInterceptor(
        secureStorage,
        refreshDio: Dio(_baseOptions),
        onSessionExpired: onSessionExpired,
      ),
      if (kDebugMode) LoggingInterceptor(),
    ]);
  }

  static final BaseOptions _baseOptions = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: connectTimeout,
    sendTimeout: sendTimeout,
    receiveTimeout: receiveTimeout,
  );

  // TODO: replace with the real API URL.
  static const String baseUrl = 'https://api.example.com/';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static Options languageOptions(String languageCode) => Options(
    headers: {'Accept-Language': languageCode.startsWith('ar') ? 'ar' : 'en'},
  );

  final Dio _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _guarded(
    () => _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _guarded(
    () => _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _guarded(
    () => _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _guarded(
    () => _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _guarded(
    () => _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> _guarded<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      // A cancelled request is deliberate, so it is not turned into an error.
      if (e.type == DioExceptionType.cancel) rethrow;
      throw _toAppException(e);
    }
  }

  static const int _unauthorized = 401;

  static AppException _toAppException(DioException e) {
    final String message = e.message ?? e.type.name;
    final int? statusCode = e.response?.statusCode;
    return switch (e.type) {
      DioExceptionType.badResponse when statusCode == _unauthorized =>
        UnauthorizedException(message),
      DioExceptionType.badResponse => ServerException(
        message,
        code: statusCode,
      ),
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => NetworkException(message),
      _ => ServerException(message),
    };
  }
}
