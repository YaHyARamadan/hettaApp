import 'package:hetta/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';

/// An order chat without a server: a greeting each way.
final class ChatFakeDataSource implements ChatRemoteDataSource {
  @override
  Stream<List<ChatMessage>> watch(String orderId) => Stream.value([
    ChatMessage(
      id: '1',
      body: 'Hi, please ring twice',
      sentAt: DateTime.now().subtract(const Duration(minutes: 5)),
      isMine: false,
    ),
    ChatMessage(
      id: '2',
      body: "OK, I'm at the restaurant",
      sentAt: DateTime.now().subtract(const Duration(minutes: 2)),
      isMine: true,
    ),
  ]);

  @override
  Future<void> send(String orderId, String body) async {}

  @override
  Future<void> answerPrice(String changeId, {required bool accept}) async {}

  @override
  Future<void> answerPayment(String entryId, {required bool mine}) async {}
}
