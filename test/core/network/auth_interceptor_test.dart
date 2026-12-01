import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/core/network/interceptors/auth_interceptor.dart';

import '../../helpers/memory_secure_storage.dart';

/// Answers each request from [handler] and records what was sent.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final (int, Object?) Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (int status, Object? body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late MemorySecureStorage storage;
  late int sessionExpiredCalls;

  setUp(() {
    storage = MemorySecureStorage()
      ..accessToken = 'old-access'
      ..refreshToken = 'old-refresh';
    sessionExpiredCalls = 0;
  });

  /// A Dio whose /data endpoint accepts only the 'new-access' token, and a
  /// refresh Dio answered by [refreshHandler].
  (Dio, _FakeAdapter, _FakeAdapter) build(
    (int, Object?) Function(RequestOptions) refreshHandler,
  ) {
    final apiAdapter = _FakeAdapter(
      (options) => options.headers['Authorization'] == 'Bearer new-access'
          ? (200, {'ok': true})
          : (401, {'error': 'expired'}),
    );
    final refreshAdapter = _FakeAdapter((options) {
      if (options.path == ApiEndpoints.refreshToken) {
        return refreshHandler(options);
      }
      // Retried requests go through the refresh Dio as well.
      return apiAdapter.handler(options);
    });
    final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
    final dio = Dio()..httpClientAdapter = apiAdapter;
    dio.interceptors.add(
      AuthInterceptor(
        storage,
        refreshDio: refreshDio,
        onSessionExpired: () async => sessionExpiredCalls++,
      ),
    );
    return (dio, apiAdapter, refreshAdapter);
  }

  test('a 401 refreshes the tokens and retries the request once', () async {
    final (dio, _, refreshAdapter) = build(
      (options) =>
          (200, {'accessToken': 'new-access', 'refreshToken': 'new-refresh'}),
    );

    final response = await dio.get<Map<String, dynamic>>('/data');

    expect(response.data, {'ok': true});
    expect(storage.accessToken, 'new-access');
    expect(storage.refreshToken, 'new-refresh');
    final refreshCall = refreshAdapter.requests.first;
    expect(refreshCall.data, {'refreshToken': 'old-refresh'});
    expect(sessionExpiredCalls, 0);
  });

  test('a failed refresh ends the session and surfaces the 401', () async {
    final (dio, _, _) = build((options) => (401, {'error': 'revoked'}));

    await expectLater(
      dio.get<Object?>('/data'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(sessionExpiredCalls, 1);
  });

  test('a retry that still gets 401 does not refresh again', () async {
    // The refresh "succeeds" but hands back a token /data still rejects.
    final (dio, _, refreshAdapter) = build(
      (options) => (200, {'accessToken': 'still-bad', 'refreshToken': 'r2'}),
    );

    await expectLater(dio.get<Object?>('/data'), throwsA(isA<DioException>()));
    final refreshCalls = refreshAdapter.requests.where(
      (options) => options.path == ApiEndpoints.refreshToken,
    );
    expect(refreshCalls, hasLength(1));
  });

  test('without a refresh token the session ends right away', () async {
    storage.refreshToken = null;
    final (dio, _, refreshAdapter) = build((options) => (200, {}));

    await expectLater(dio.get<Object?>('/data'), throwsA(isA<DioException>()));
    expect(sessionExpiredCalls, 1);
    expect(refreshAdapter.requests, isEmpty);
  });

  test('other errors pass through without a refresh', () async {
    final adapter = _FakeAdapter((options) => (500, {'error': 'boom'}));
    final refreshAdapter = _FakeAdapter((options) => (200, {}));
    final dio = Dio()..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        storage,
        refreshDio: Dio()..httpClientAdapter = refreshAdapter,
        onSessionExpired: () async => sessionExpiredCalls++,
      ),
    );

    await expectLater(dio.get<Object?>('/data'), throwsA(isA<DioException>()));
    expect(refreshAdapter.requests, isEmpty);
    expect(sessionExpiredCalls, 0);
  });
}
