import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/features/chat/domain/repositories/chat_repository.dart';

final class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._source);

  final ChatRemoteDataSource _source;

  @override
  Stream<Either<Failure, List<ChatMessage>>> watch(String orderId) => _source
      .watch(orderId)
      .map<Either<Failure, List<ChatMessage>>>(Right.new)
      .handleError((Object _) {}, test: (_) => false)
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stack, sink) =>
              sink.add(const Left(NetworkFailure('Chat connection lost.'))),
        ),
      );

  @override
  Future<Either<Failure, Unit>> send(String orderId, String body) =>
      guardRequest(() async {
        await _source.send(orderId, body);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> answerPrice(
    String changeId, {
    required bool accept,
  }) => guardRequest(() async {
    await _source.answerPrice(changeId, accept: accept);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> answerPayment(
    String entryId, {
    required bool mine,
  }) => guardRequest(() async {
    await _source.answerPayment(entryId, mine: mine);
    return unit;
  });
}
