import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class ChatRemoteDataSource {
  Stream<List<ChatMessage>> watch(String orderId);
  Future<void> send(String orderId, String body);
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
}
