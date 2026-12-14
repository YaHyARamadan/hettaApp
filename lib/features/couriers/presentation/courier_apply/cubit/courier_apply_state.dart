import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';

/// What the page shows: the explanation (first time, or after a
/// rejection), the form, or the answer to the last application.
enum CourierApplyStep { loading, failed, intro, form, pending, approved }

final class CourierApplyState extends Equatable {
  const CourierApplyState({
    this.isLoading = true,
    this.loadFailure,
    this.application,
    this.filling = false,
    this.vehicle,
    this.isStudent = false,
    this.papers = const {},
    this.uploading,
    this.isSending = false,
    this.failure,
    this.knownName = '',
    this.knownPhone = '',
  });

  final bool isLoading;
  final Failure? loadFailure;

  /// The latest application, or null before the first.
  final CourierApplication? application;

  /// True once the customer started (or restarted) the form.
  final bool filling;
  final CourierVehicle? vehicle;
  final bool isStudent;

  /// The uploaded pictures' storage paths.
  final Map<CourierPaper, String> papers;

  /// The paper whose picture is uploading.
  final CourierPaper? uploading;
  final bool isSending;

  /// Why the last upload or send failed; cleared when the next one starts.
  final Failure? failure;

  /// From the profile, to fill the form in.
  final String knownName;
  final String knownPhone;

  CourierApplyStep get step {
    if (isLoading) return CourierApplyStep.loading;
    if (loadFailure != null) return CourierApplyStep.failed;
    return switch (application?.status) {
      CourierApplicationStatus.pending => CourierApplyStep.pending,
      CourierApplicationStatus.approved => CourierApplyStep.approved,
      _ => filling ? CourierApplyStep.form : CourierApplyStep.intro,
    };
  }

  /// The papers the chosen vehicle needs.
  List<CourierPaper> get neededPapers => CourierPaper.neededFor(vehicle);

  CourierApplyState copyWith({
    bool? isLoading,
    Failure? Function()? loadFailure,
    CourierApplication? Function()? application,
    bool? filling,
    CourierVehicle? vehicle,
    bool? isStudent,
    Map<CourierPaper, String>? papers,
    CourierPaper? Function()? uploading,
    bool? isSending,
    Failure? Function()? failure,
    String? knownName,
    String? knownPhone,
  }) => CourierApplyState(
    isLoading: isLoading ?? this.isLoading,
    loadFailure: loadFailure == null ? this.loadFailure : loadFailure(),
    application: application == null ? this.application : application(),
    filling: filling ?? this.filling,
    vehicle: vehicle ?? this.vehicle,
    isStudent: isStudent ?? this.isStudent,
    papers: papers ?? this.papers,
    uploading: uploading == null ? this.uploading : uploading(),
    isSending: isSending ?? this.isSending,
    failure: failure == null ? this.failure : failure(),
    knownName: knownName ?? this.knownName,
    knownPhone: knownPhone ?? this.knownPhone,
  );

  @override
  List<Object?> get props => [
    isLoading,
    loadFailure,
    application,
    filling,
    vehicle,
    isStudent,
    papers,
    uploading,
    isSending,
    failure,
    knownName,
    knownPhone,
  ];
}
