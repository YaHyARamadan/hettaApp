import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/shared/data/models/payment_record_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';

class ChatService {
  Stream<List<ChatMessage>> watch(String orderId) {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    return AppServices.supabase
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

  Future<void> send(String orderId, String body) => supabaseGuard(
    () => AppServices.supabase.from('order_messages').insert({
      'order_id': int.tryParse(orderId) ?? -1,
      'body': body,
    }),
  );

  Future<void> answerPrice(String changeId, {required bool accept}) =>
      supabaseGuard(
        () => AppServices.supabase.rpc<void>(
          'customer_respond_price',
          params: {'change_id': int.tryParse(changeId) ?? -1, 'accept': accept},
        ),
      );

  Future<void> answerPayment(String entryId, {required bool mine}) =>
      supabaseGuard(
        () => AppServices.supabase.rpc<void>(
          'customer_answer_payment',
          params: {'entry_id': int.tryParse(entryId) ?? -1, 'ok': mine},
        ),
      );
}
