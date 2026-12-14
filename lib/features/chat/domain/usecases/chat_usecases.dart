import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/features/chat/domain/repositories/chat_repository.dart';

class WatchChatUseCase {
  const WatchChatUseCase(this._repository);

  final ChatRepository _repository;

  Stream<Either<Failure, List<ChatMessage>>> call(String orderId) =>
      _repository.watch(orderId);
}

/// Sends a trimmed, non-empty message of at most 1000 characters.
class SendChatMessageUseCase {
  const SendChatMessageUseCase(this._repository);

  final ChatRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, String body) {
    final String text = body.trim();
    if (text.isEmpty || text.length > 1000) {
      return Future.value(const Left(ValidationFailure('Empty message.')));
    }
    return _repository.send(orderId, text);
  }
}

/// The customer answers a price card or a payment card in the chat.
class AnswerChatCardUseCase {
  const AnswerChatCardUseCase(this._repository);

  final ChatRepository _repository;

  Future<Either<Failure, Unit>> price(
    String changeId, {
    required bool accept,
  }) => _repository.answerPrice(changeId, accept: accept);

  Future<Either<Failure, Unit>> payment(String entryId, {required bool mine}) =>
      _repository.answerPayment(entryId, mine: mine);
}
