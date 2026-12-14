import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/shared/data/models/payment_record_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class ChatRemoteDataSource {
  Stream<List<ChatMessage>> watch(String orderId);
  Future<void> send(String orderId, String body);
  Future<void> answerPrice(String changeId, {required bool accept});
  Future<void> answerPayment(String entryId, {required bool mine});
}

/// Messages live in `order_messages`; Supabase Realtime pushes new ones.
final class ChatSupabaseDataSource implements ChatRemoteDataSource {
  const ChatSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<ChatMessage>> watch(String orderId) {
    final String? me = _client.auth.currentUser?.id;
    return _client
        .from('order_messages')
        .stream(primaryKey: ['id'])
        .eq('order_id', int.tryParse(orderId) ?? -1)
        .order('created_at', ascending: true)
        .map(
          (rows) => [
            for (final row in rows)
              ChatMessage(
                id: '${row['id']}',
                body: '${row['body'] ?? ''}',
                sentAt:
                    DateTime.tryParse('${row['created_at']}')?.toLocal() ??
                    DateTime.now(),
                isMine: row['sender_id'] == me,
                // Older databases have no kind: every row is typed text.
                step: row['kind'] == 'step'
                    ? RiderStep.parse(row['body'])
                    : null,
                price: row['kind'] == 'price'
                    ? PriceChangeModel.fromChatBody('${row['body']}')
                    : null,
                payment: row['kind'] == 'payment'
                    ? PaymentRecordModel.fromChatBody('${row['body']}')
                    : null,
                photoUrl: row['kind'] == 'photo' ? '${row['body']}' : null,
              ),
          ],
        );
  }

  @override
  Future<void> send(String orderId, String body) => supabaseGuard(
    () => _client.from('order_messages').insert({
      'order_id': int.tryParse(orderId) ?? -1,
      'body': body,
    }),
  );

  @override
  Future<void> answerPrice(String changeId, {required bool accept}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'customer_respond_price',
          params: {'change_id': int.tryParse(changeId) ?? -1, 'accept': accept},
        ),
      );

  @override
  Future<void> answerPayment(String entryId, {required bool mine}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'customer_answer_payment',
          params: {'entry_id': int.tryParse(entryId) ?? -1, 'ok': mine},
        ),
      );
}
