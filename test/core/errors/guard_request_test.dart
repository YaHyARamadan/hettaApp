import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';

void main() {
  Failure leftOf(Either<Failure, Object?> result) =>
      result.fold((f) => f, (_) => fail('expected a failure'));

  test('returns the value on success', () async {
    final result = await guardRequest(() async => 42);
    expect(result, const Right<Failure, int>(42));
  });

  test('maps a network exception to a network failure', () async {
    final result = await guardRequest<Object?>(
      () async => throw const NetworkException('offline'),
    );
    expect(leftOf(result), isA<NetworkFailure>());
  });

  test('maps an unauthorized exception to an unauthorized failure', () async {
    final result = await guardRequest<Object?>(
      () async => throw const UnauthorizedException('expired'),
    );
    expect(leftOf(result), isA<UnauthorizedFailure>());
  });

  test('keeps the status code of a server exception', () async {
    final result = await guardRequest<Object?>(
      () async => throw const ServerException('boom', code: 503),
    );
    expect((leftOf(result) as ServerFailure).code, 503);
  });

  test('an unexpected error never leaks its text into the failure', () async {
    final result = await guardRequest<Object?>(
      () async => throw StateError('secret-token-abc123'),
    );
    final failure = leftOf(result);
    expect(failure, isA<ServerFailure>());
    expect(failure.message, isNot(contains('secret-token-abc123')));
  });
}
