import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class ReportsRemoteDataSource {
  Future<List<Report>> list();
  Future<String> open(String subject, String body, String? orderId);
  Stream<List<ReportMessage>> watch(String reportId);
  Future<void> reply(String reportId, String body);
  Future<void> setStatus(String reportId, ReportStatus status);
}

final class ReportsSupabaseDataSource implements ReportsRemoteDataSource {
  const ReportsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  DateTime _date(Object? value) =>
      DateTime.tryParse('$value')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<List<Report>> list() => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>('list_tickets');
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        Report(
          id: '${row['id']}',
          subject: '${row['subject'] ?? ''}',
          status: ReportStatus.parse(row['status']),
          updatedAt: _date(row['updated_at']),
          orderId: row['order_id'] == null ? null : '${row['order_id']}',
          customerName: '${row['customer_name'] ?? ''}',
          customerEmail: '${row['customer_email'] ?? ''}',
        ),
    ];
  });

  @override
  Future<String> open(String subject, String body, String? orderId) =>
      supabaseGuard(() async {
        final Map<String, dynamic> row = await _client
            .from('support_tickets')
            .insert({
              'subject': subject,
              'order_id': orderId == null ? null : int.tryParse(orderId),
            })
            .select('id')
            .single();
        final String id = '${row['id']}';
        await reply(id, body);
        return id;
      });

  @override
  Stream<List<ReportMessage>> watch(String reportId) {
    final String? me = _client.auth.currentUser?.id;
    return _client
        .from('ticket_messages')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', int.tryParse(reportId) ?? -1)
        .order('created_at', ascending: true)
        .map(
          (rows) => [
            for (final row in rows)
              ReportMessage(
                id: '${row['id']}',
                body: '${row['body'] ?? ''}',
                fromStaff: row['from_staff'] == true,
                isMine: row['sender_id'] == me,
                sentAt: _date(row['created_at']),
              ),
          ],
        );
  }

  @override
  Future<void> reply(String reportId, String body) => supabaseGuard(() async {
    final String role = '${await _client.rpc<dynamic>('my_role')}';
    await _client.from('ticket_messages').insert({
      'ticket_id': int.tryParse(reportId) ?? -1,
      'body': body,
      'from_staff': role == 'admin' || role == 'support',
    });
  });

  @override
  Future<void> setStatus(String reportId, ReportStatus status) => supabaseGuard(
    () => _client
        .from('support_tickets')
        .update({'status': status.wire})
        .eq('id', int.tryParse(reportId) ?? -1),
  );
}
