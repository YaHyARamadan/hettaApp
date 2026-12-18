import 'dart:typed_data';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

enum CourierFormProblem {
  vehicle,
  name,
  phone,
  address,
  city,
  age,
  papers;

  static CourierFormProblem? of(Failure failure) => failure is ValidationFailure
      ? CourierFormProblem.values.asNameMap()[failure.message]
      : null;
}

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

class CouriersService {
  static const String _bucket = 'courier-docs';
  static const int minAge = 18;
  static const int maxAge = 70;

  static String cleanPhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s-]'), '');

  static CourierFormProblem? problemOf({
    required CourierVehicle? vehicle,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required int? age,
    required Map<CourierPaper, String> papers,
  }) {
    final String name = fullName.trim();
    if (vehicle == null) return CourierFormProblem.vehicle;
    if (name.length < 2 || name.length > 80) return CourierFormProblem.name;
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(cleanPhone(phone))) {
      return CourierFormProblem.phone;
    }
    if (address.trim().length < 3) return CourierFormProblem.address;
    if (city.trim().length < 2) return CourierFormProblem.city;
    if (age == null || age < minAge || age > maxAge) {
      return CourierFormProblem.age;
    }
    final bool hasPapers = CourierPaper.neededFor(
      vehicle,
    ).every((paper) => (papers[paper] ?? '').isNotEmpty);
    return hasPapers ? null : CourierFormProblem.papers;
  }

  Future<CourierApplication?> mine() => supabaseGuard(() async {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    if (me == null) return null;
    final Map<String, dynamic>? row = await AppServices.supabase
        .from('courier_applications')
        .select()
        .eq('user_id', me)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : courierApplicationFromRow(row);
  });

  Future<String> uploadPaper(Uint8List bytes, {required String extension}) =>
      supabaseGuard(() async {
        final String me = AppServices.supabase.auth.currentUser!.id;
        final String path =
            '$me/${DateTime.now().microsecondsSinceEpoch}.$extension';
        await AppServices.supabase.storage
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

  Future<void> submit({
    required CourierVehicle? vehicle,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required int? age,
    required bool isStudent,
    required Map<CourierPaper, String> papers,
  }) async {
    final CourierFormProblem? problem = problemOf(
      vehicle: vehicle,
      fullName: fullName,
      phone: phone,
      address: address,
      city: city,
      age: age,
      papers: papers,
    );
    if (problem != null) {
      throw ValidationFailure(problem.name);
    }
    final CourierVehicle by = vehicle!;
    final CourierApplicationDraft draft = CourierApplicationDraft(
      vehicle: by,
      fullName: fullName.trim(),
      phone: cleanPhone(phone),
      address: address.trim(),
      city: city.trim(),
      age: age!,
      isStudent: isStudent,
      papers: {
        for (final CourierPaper paper in CourierPaper.neededFor(by))
          paper: papers[paper]!,
      },
    );
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'submit_courier_application',
        params: {
          'vehicle': draft.vehicle.name,
          'full_name': draft.fullName,
          'phone': draft.phone,
          'address': draft.address,
          'city': draft.city,
          'age': draft.age,
          'is_student': draft.isStudent,
          for (final MapEntry(key: paper, value: column)
              in _paperColumns.entries)
            column: draft.papers[paper] ?? '',
        },
      ),
    );
  }

  Future<List<CourierApplication>> applications({required bool pending}) =>
      supabaseGuard(() async {
        final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
          'admin_courier_applications',
          params: {'status_filter': pending ? 'pending' : 'reviewed'},
        );
        return [
          for (final row in rows)
            courierApplicationFromRow(row as Map<String, dynamic>),
        ];
      });

  Future<String> paperLink(String path) => supabaseGuard(
    () =>
        AppServices.supabase.storage.from(_bucket).createSignedUrl(path, 600),
  );

  Future<void> review(
    String applicationId, {
    required bool approve,
    String reason = '',
  }) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'admin_review_courier_application',
      params: {
        'application_id': int.parse(applicationId),
        'approve': approve,
        'reason': reason,
      },
    ),
  );
}
