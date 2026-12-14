import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';

/// The conversation between a customer and the rider of one order.
abstract interface class ChatRepository {
  /// Every message of the order, oldest first, updated live.
  Stream<Either<Failure, List<ChatMessage>>> watch(String orderId);

  Future<Either<Failure, Unit>> send(String orderId, String body);

  /// The customer's answer to a new price the rider asked for.
  Future<Either<Failure, Unit>> answerPrice(
    String changeId, {
    required bool accept,
  });

  /// The customer confirms money the rider recorded, or says it was not
  /// them (which opens a report).
  Future<Either<Failure, Unit>> answerPayment(
    String entryId, {
    required bool mine,
  });
}
