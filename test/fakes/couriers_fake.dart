import 'dart:typed_data';

import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';

/// Test-only data source: applications in memory, reviewed like the
/// server does (migration 0030): one waiting at a time, a decision once.
final class CouriersMockDataSource implements CouriersRemoteDataSource {
  CouriersMockDataSource();

  final List<CourierApplication> all = [];
  final List<String> uploaded = [];

  /// Paths whose link fails, like an expired or missing picture.
  final Set<String> brokenLinks = {};

  @override
  Future<CourierApplication?> mine() async => all.isEmpty ? null : all.last;

  @override
  Future<String> uploadPaper(Uint8List bytes, String extension) async {
    final String path = 'test-user/${uploaded.length}.$extension';
    uploaded.add(path);
    return path;
  }

  @override
  Future<void> submit(CourierApplicationDraft draft) async {
    if (all.any((a) => a.isPending)) {
      throw const ServerException('application already under review');
    }
    all.add(
      CourierApplication(
        id: '${all.length + 1}',
        vehicle: draft.vehicle,
        fullName: draft.fullName,
        phone: draft.phone,
        address: draft.address,
        city: draft.city,
        age: draft.age,
        isStudent: draft.isStudent,
        papers: draft.papers,
        status: CourierApplicationStatus.pending,
        createdAt: DateTime(2026, 12, 7, 10),
        email: 'test@hetta.com',
      ),
    );
  }

  @override
  Future<List<CourierApplication>> applications({
    required bool pending,
  }) async => [
    for (final CourierApplication a in all)
      if (a.isPending == pending) a,
  ];

  @override
  Future<String> paperLink(String path) async {
    if (brokenLinks.contains(path)) throw const ServerException('not found');
    return 'assets/images/products/burger.png';
  }

  @override
  Future<void> review(String applicationId, bool approve, String reason) async {
    final int i = all.indexWhere((a) => a.id == applicationId);
    final CourierApplication a = all[i];
    if (!a.isPending) throw const ServerException('already reviewed');
    all[i] = CourierApplication(
      id: a.id,
      vehicle: a.vehicle,
      fullName: a.fullName,
      phone: a.phone,
      address: a.address,
      city: a.city,
      age: a.age,
      isStudent: a.isStudent,
      papers: a.papers,
      status: approve
          ? CourierApplicationStatus.approved
          : CourierApplicationStatus.rejected,
      createdAt: a.createdAt,
      rejectReason: approve ? '' : reason,
      reviewedAt: DateTime(2026, 12, 7, 12),
      email: a.email,
    );
  }
}
