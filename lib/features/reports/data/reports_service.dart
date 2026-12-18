import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException;

const int maxReportPiasters = 100000000;
const int maxCreditPiasters = 50000;

class ReportsService {
  static const String _photos = 'report-photos';
  static const int minProblemLength = 5;
  static const List<int> discountPercents = [10, 15, 20, 25, 50];

  DateTime _date(Object? value) =>
      DateTime.tryParse('$value')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);

  int? _optionalInt(Object? value) =>
      value == null ? null : int.tryParse('$value');

  Future<List<Report>> list() => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      'list_tickets',
    );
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

  Future<String> open({
    required String subject,
    required String body,
    String? orderId,
  }) async {
    if (subject.trim().isEmpty || body.trim().isEmpty) {
      throw const ValidationFailure('Subject and text.');
    }
    return supabaseGuard(() async {
      try {
        final Object? id = await AppServices.supabase.rpc<dynamic>(
          'open_support_ticket',
          params: {
            'subject': subject.trim(),
            'body': body.trim(),
            'order_id': orderId == null ? null : int.tryParse(orderId),
          },
        );
        return '$id';
      } on PostgrestException catch (error) {
        if (error.code != 'PGRST202') rethrow;
      }
      final Map<String, dynamic> row = await AppServices.supabase
          .from('support_tickets')
          .insert({
            'subject': subject.trim(),
            'order_id': orderId == null ? null : int.tryParse(orderId),
          })
          .select('id')
          .single();
      final String id = '${row['id']}';
      await reply(id, body.trim());
      return id;
    });
  }

  Stream<List<ReportMessage>> watch(String reportId) {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    final Map<String, String?> links = {};
    Future<String?> link(String path) async => links[path] ??= await AppServices
        .supabase
        .storage
        .from(_photos)
        .createSignedUrl(path, 3600)
        .then<String?>((url) => url, onError: (_) => null);
    return AppServices.supabase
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

  Future<void> reply(String reportId, String body) async {
    if (body.trim().isEmpty) {
      throw const ValidationFailure('Empty message.');
    }
    await supabaseGuard(() async {
      final String role =
          '${await AppServices.supabase.rpc<dynamic>('my_role')}';
      await AppServices.supabase.from('ticket_messages').insert({
        'ticket_id': int.tryParse(reportId) ?? -1,
        'body': body.trim(),
        'from_staff': role == 'admin' || role == 'support',
      });
    });
  }

  Future<void> setStatus(String reportId, ReportStatus status) => supabaseGuard(
    () => AppServices.supabase
        .from('support_tickets')
        .update({'status': status.wire})
        .eq('id', int.tryParse(reportId) ?? -1),
  );

  Future<String> openOrderProblem({
    required String orderId,
    required String body,
    ReportPhoto? photo,
  }) async {
    if (body.trim().length < minProblemLength) {
      throw const ValidationFailure('What happened.');
    }
    return supabaseGuard(() async {
      String? path;
      if (photo != null) {
        final String me = AppServices.supabase.auth.currentUser!.id;
        path =
            '$me/${DateTime.now().microsecondsSinceEpoch}.${photo.extension}';
        await AppServices.supabase.storage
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
      final Object? id = await AppServices.supabase.rpc<dynamic>(
        'open_order_report',
        params: {
          'order_id': int.tryParse(orderId) ?? -1,
          'body': body.trim(),
          'photo_path': path,
        },
      );
      return '$id';
    });
  }

  Future<void> giveCredit(String reportId, int amountInPiasters) async {
    if (amountInPiasters < 100 || amountInPiasters > maxCreditPiasters) {
      throw const ValidationFailure('Amount.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'support_give_credit',
        params: {
          'ticket_id': int.tryParse(reportId) ?? -1,
          'amount_piasters': amountInPiasters,
        },
      ),
    );
  }

  Future<String> sendCode(String reportId, int percentOff) async {
    if (percentOff < 5 || percentOff > 50) {
      throw const ValidationFailure('Percent.');
    }
    return supabaseGuard(() async {
      final Object? code = await AppServices.supabase.rpc<dynamic>(
        'support_send_code',
        params: {
          'ticket_id': int.tryParse(reportId) ?? -1,
          'percent_off': percentOff,
        },
      );
      return '${code ?? ''}';
    });
  }

  Future<void> decide(String reportId, MoneyDecision decision) async {
    if (decision.refundInPiasters < 0 ||
        decision.refundInPiasters > maxReportPiasters) {
      throw const ValidationFailure('Amount.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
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
  }

  Future<String> evidence(String reportId) => supabaseGuard(
    () async =>
        '${await AppServices.supabase.rpc<dynamic>('admin_evidence_report', params: {'ticket_id': int.tryParse(reportId) ?? -1}) ?? ''}',
  );
}
