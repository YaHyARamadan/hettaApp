import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:hetta/features/couriers/domain/repositories/couriers_repository.dart';

/// What is missing or wrong in an application form. A refused form comes
/// back as a [ValidationFailure] whose message is the problem's name.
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

class GetMyCourierApplicationUseCase {
  const GetMyCourierApplicationUseCase(this._repository);

  final CouriersRepository _repository;

  Future<Either<Failure, CourierApplication?>> call() => _repository.mine();
}

class UploadCourierPaperUseCase {
  const UploadCourierPaperUseCase(this._repository);

  final CouriersRepository _repository;

  Future<Either<Failure, String>> call(
    Uint8List bytes, {
    required String extension,
  }) => _repository.uploadPaper(bytes, extension: extension);
}

/// Checks the form the way the server does (migration 0030), so the
/// customer hears what to fix before anything is sent.
class SubmitCourierApplicationUseCase {
  const SubmitCourierApplicationUseCase(this._repository);

  static const int minAge = 18;
  static const int maxAge = 70;

  final CouriersRepository _repository;

  /// Spaces and dashes go; a leading + may stay.
  static String cleanPhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s-]'), '');

  /// The first problem in the form, or null when it can be sent.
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
    final bool hasPapers = CourierPaper.neededFor(vehicle)
        .every((paper) => (papers[paper] ?? '').isNotEmpty);
    return hasPapers ? null : CourierFormProblem.papers;
  }

  Future<Either<Failure, Unit>> call({
    required CourierVehicle? vehicle,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required int? age,
    required bool isStudent,
    required Map<CourierPaper, String> papers,
  }) {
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
      return Future.value(Left(ValidationFailure(problem.name)));
    }
    // With no problem, the vehicle and the age are there.
    final CourierVehicle by = vehicle!;
    return _repository.submit(
      CourierApplicationDraft(
        vehicle: by,
        fullName: fullName.trim(),
        phone: cleanPhone(phone),
        address: address.trim(),
        city: city.trim(),
        age: age!,
        isStudent: isStudent,
        // Only the papers this vehicle needs.
        papers: {
          for (final CourierPaper paper in CourierPaper.neededFor(by))
            paper: papers[paper]!,
        },
      ),
    );
  }
}

class GetCourierApplicationsUseCase {
  const GetCourierApplicationsUseCase(this._repository);

  final CouriersRepository _repository;

  Future<Either<Failure, List<CourierApplication>>> call({
    required bool pending,
  }) => _repository.applications(pending: pending);
}

class GetCourierPaperLinkUseCase {
  const GetCourierPaperLinkUseCase(this._repository);

  final CouriersRepository _repository;

  Future<Either<Failure, String>> call(String path) =>
      _repository.paperLink(path);
}

/// Approves, or rejects with a reason the applicant will read.
class ReviewCourierApplicationUseCase {
  const ReviewCourierApplicationUseCase(this._repository);

  static const int minReason = 3;

  final CouriersRepository _repository;

  Future<Either<Failure, Unit>> call(
    String applicationId, {
    required bool approve,
    String reason = '',
  }) {
    final String why = reason.trim();
    if (!approve && why.length < minReason) {
      return Future.value(const Left(ValidationFailure('reason')));
    }
    return _repository.review(
      applicationId,
      approve: approve,
      reason: approve ? '' : why,
    );
  }
}
