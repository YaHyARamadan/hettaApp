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
}
