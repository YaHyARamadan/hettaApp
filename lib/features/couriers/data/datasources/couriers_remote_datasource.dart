import 'dart:typed_data';

import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, SupabaseClient;

abstract interface class CouriersRemoteDataSource {
  Future<CourierApplication?> mine();
  Future<String> uploadPaper(Uint8List bytes, String extension);
  Future<void> submit(CourierApplicationDraft draft);
  Future<List<CourierApplication>> applications({required bool pending});
  Future<String> paperLink(String path);
  Future<void> review(String applicationId, bool approve, String reason);
}

/// The column of each paper (migration 0030).
const Map<CourierPaper, String> _paperColumns = {
  CourierPaper.idFront: 'id_front',
  CourierPaper.idBack: 'id_back',
  CourierPaper.drivingLicense: 'driving_license',
  CourierPaper.vehicleLicense: 'vehicle_license',
};

DateTime? _time(Object? value) =>
    value == null ? null : DateTime.tryParse('$value')?.toLocal();

CourierApplication courierApplicationFromRow(Map<String, dynamic> row) =>
    CourierApplication(
      id: '${row['id']}',
      vehicle: CourierVehicle.parse(row['vehicle']),
      fullName: '${row['full_name'] ?? ''}',
      phone: '${row['phone'] ?? ''}',
      address: '${row['address'] ?? ''}',
      city: '${row['city'] ?? ''}',
      age: (row['age'] as num?)?.toInt() ?? 0,
      isStudent: row['is_student'] == true,
      papers: {
        for (final MapEntry(key: paper, value: column) in _paperColumns.entries)
          if ('${row[column] ?? ''}'.isNotEmpty) paper: '${row[column]}',
      },
      status: CourierApplicationStatus.parse(row['status']),
      createdAt:
          _time(row['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      rejectReason: '${row['reject_reason'] ?? ''}',
      reviewedAt: _time(row['reviewed_at']),
      email: '${row['email'] ?? ''}',
    );

/// Applications on Supabase: a table the customer reads (its own rows), a
/// private bucket for the papers and functions that write.
final class CouriersSupabaseDataSource implements CouriersRemoteDataSource {
  const CouriersSupabaseDataSource(this._client);

  final SupabaseClient _client;

  static const String _bucket = 'courier-docs';

  @override
  Future<CourierApplication?> mine() => supabaseGuard(() async {
    final String? me = _client.auth.currentUser?.id;
    if (me == null) return null;
    final Map<String, dynamic>? row = await _client
        .from('courier_applications')
        .select()
        .eq('user_id', me)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : courierApplicationFromRow(row);
  });

  @override
  Future<String> uploadPaper(Uint8List bytes, String extension) =>
      supabaseGuard(() async {
        final String me = _client.auth.currentUser!.id;
        // A new name each time: nothing is ever replaced.
        final String path =
            '$me/${DateTime.now().microsecondsSinceEpoch}.$extension';
        await _client.storage
            .from(_bucket)
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
              ),
            );
        return path;
      });

  @override
  Future<void> submit(CourierApplicationDraft draft) => supabaseGuard(
    () => _client.rpc<void>(
      'submit_courier_application',
      params: {
        'vehicle': draft.vehicle.name,
        'full_name': draft.fullName,
        'phone': draft.phone,
        'address': draft.address,
        'city': draft.city,
        'age': draft.age,
        'is_student': draft.isStudent,
        for (final MapEntry(key: paper, value: column) in _paperColumns.entries)
          column: draft.papers[paper] ?? '',
      },
    ),
  );

  @override
  Future<List<CourierApplication>> applications({required bool pending}) =>
      supabaseGuard(() async {
        final List<dynamic> rows = await _client.rpc<List<dynamic>>(
          'admin_courier_applications',
          params: {'status_filter': pending ? 'pending' : 'reviewed'},
        );
        return [
          for (final row in rows)
            courierApplicationFromRow(row as Map<String, dynamic>),
        ];
      });

  @override
  Future<String> paperLink(String path) => supabaseGuard(
    () => _client.storage.from(_bucket).createSignedUrl(path, 600),
  );

  @override
  Future<void> review(String applicationId, bool approve, String reason) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'admin_review_courier_application',
          params: {
            'application_id': int.parse(applicationId),
            'approve': approve,
            'reason': reason,
          },
        ),
      );
}
