import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException, SupabaseClient;

abstract interface class ReportsRemoteDataSource {
  Future<List<Report>> list();
  Future<String> open(String subject, String body, String? orderId);
  Stream<List<ReportMessage>> watch(String reportId);
  Future<void> reply(String reportId, String body);
  Future<void> setStatus(String reportId, ReportStatus status);
  Future<String> openOrderProblem(
    String orderId,
    String body,
    ReportPhoto? photo,
  );
  Future<void> giveCredit(String reportId, int amountInPiasters);
  Future<String> sendCode(String reportId, int percentOff);
  Future<void> decide(String reportId, MoneyDecision decision);
  Future<String> evidence(String reportId);
}

final class ReportsSupabaseDataSource implements ReportsRemoteDataSource {
  const ReportsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  /// The private bucket of report screenshots (migration 0036).
  static const String _photos = 'report-photos';

  DateTime _date(Object? value) =>
      DateTime.tryParse('$value')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);

  int? _optionalInt(Object? value) =>
      value == null ? null : int.tryParse('$value');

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
          isMoney: row['kind'] == 'fraud',
          riderName: '${row['rider_name'] ?? ''}',
          riderPhone: '${row['rider_phone'] ?? ''}',
          claimedInPiasters: _optionalInt(row['claimed_piasters']),
          refundInPiasters: _optionalInt(row['refund_piasters']),
          decided: row['decided'] == true,
          isOrderProblem: row['kind'] == 'order',
          customerPhone: '${row['customer_phone'] ?? ''}',
          creditGivenInPiasters: _optionalInt(row['credit_given']) ?? 0,
          codeGiven: '${row['code_given'] ?? ''}',
        ),
    ];
  });

  @override
  Future<String> open(String subject, String body, String? orderId) =>
      supabaseGuard(() async {
        // One transaction on the server (migration 0015).
        try {
          final Object? id = await _client.rpc<dynamic>(
            'open_support_ticket',
            params: {
              'subject': subject,
              'body': body,
              'order_id': orderId == null ? null : int.tryParse(orderId),
            },
          );
          return '$id';
        } on PostgrestException catch (error) {
          // PGRST202: the function is not on this database yet.
          if (error.code != 'PGRST202') rethrow;
        }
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
    // A link per screenshot, made once while the thread is open.
    final Map<String, String?> links = {};
    Future<String?> link(String path) async => links[path] ??= await _client
        .storage
        .from(_photos)
        .createSignedUrl(path, 3600)
        .then<String?>((url) => url, onError: (_) => null);
    return _client
        .from('ticket_messages')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', int.tryParse(reportId) ?? -1)
        .order('created_at', ascending: true)
        .asyncMap(
          (rows) async => [
            for (final row in rows)
              ReportMessage(
                id: '${row['id']}',
                body: '${row['body'] ?? ''}',
                fromStaff: row['from_staff'] == true,
                isMine: row['sender_id'] == me,
                sentAt: _date(row['created_at']),
                photoUrl: switch (row['attachment_path']) {
                  final String path when path.isNotEmpty => await link(path),
                  _ => null,
                },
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

  /// open_order_report (migration 0036): the screenshot goes first to the
  /// customer's own folder of the private bucket, then the server writes
  /// the report with the order's and the customer's details.
  @override
  Future<String> openOrderProblem(
    String orderId,
    String body,
    ReportPhoto? photo,
  ) => supabaseGuard(() async {
    String? path;
    if (photo != null) {
      final String me = _client.auth.currentUser!.id;
      // A new name each time: nothing is ever replaced.
      path = '$me/${DateTime.now().microsecondsSinceEpoch}.${photo.extension}';
      await _client.storage
          .from(_photos)
          .uploadBinary(
            path,
            photo.bytes,
            fileOptions: FileOptions(
              contentType: switch (photo.extension) {
                'png' => 'image/png',
                'webp' => 'image/webp',
                _ => 'image/jpeg',
              },
            ),
          );
    }
    final Object? id = await _client.rpc<dynamic>(
      'open_order_report',
      params: {
        'order_id': int.tryParse(orderId) ?? -1,
        'body': body,
        'photo_path': path,
      },
    );
    return '$id';
  });

  @override
  Future<void> giveCredit(String reportId, int amountInPiasters) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'support_give_credit',
          params: {
            'ticket_id': int.tryParse(reportId) ?? -1,
            'amount_piasters': amountInPiasters,
          },
        ),
      );

  @override
  Future<String> sendCode(String reportId, int percentOff) =>
      supabaseGuard(() async {
        final Object? code = await _client.rpc<dynamic>(
          'support_send_code',
          params: {
            'ticket_id': int.tryParse(reportId) ?? -1,
            'percent_off': percentOff,
          },
        );
        return '${code ?? ''}';
      });

  @override
  Future<void> decide(String reportId, MoneyDecision decision) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_resolve_report',
      params: {
        'ticket_id': int.tryParse(reportId) ?? -1,
        'refund_piasters': decision.refundInPiasters,
        'charge_rider': decision.chargeRider,
        'rider_action': decision.riderAction.wire,
        'note': decision.note,
      },
    ),
  );

  @override
  Future<String> evidence(String reportId) => supabaseGuard(
    () async =>
        '${await _client.rpc<dynamic>('admin_evidence_report', params: {'ticket_id': int.tryParse(reportId) ?? -1}) ?? ''}',
  );
}
