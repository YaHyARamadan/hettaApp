import 'package:equatable/equatable.dart';

/// How a rider gets around. A motorcycle or a car needs a driving license
/// and the vehicle's license.
enum CourierVehicle {
  walking,
  bicycle,
  motorcycle,
  car;

  bool get needsLicenses => this == motorcycle || this == car;

  static CourierVehicle parse(Object? value) =>
      CourierVehicle.values.asNameMap()['$value'] ?? CourierVehicle.walking;
}

enum CourierApplicationStatus {
  pending,
  approved,
  rejected;

  static CourierApplicationStatus parse(Object? value) =>
      CourierApplicationStatus.values.asNameMap()['$value'] ??
      CourierApplicationStatus.pending;
}

/// The papers an application carries, as pictures.
enum CourierPaper {
  idFront,
  idBack,
  drivingLicense,
  vehicleLicense;

  /// The papers [vehicle] needs.
  static List<CourierPaper> neededFor(CourierVehicle? vehicle) => [
    idFront,
    idBack,
    if (vehicle?.needsLicenses ?? false) ...[drivingLicense, vehicleLicense],
  ];
}

/// A customer's request to deliver with Hetta, and the admin's answer.
/// [papers] holds where each picture is stored (private: read through a
/// short-lived link).
final class CourierApplication extends Equatable {
  const CourierApplication({
    required this.id,
    required this.vehicle,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.city,
    required this.age,
    required this.isStudent,
    required this.papers,
    required this.status,
    required this.createdAt,
    this.rejectReason = '',
    this.reviewedAt,
    this.email = '',
  });

  final String id;
  final CourierVehicle vehicle;
  final String fullName;
  final String phone;
  final String address;
  final String city;
  final int age;
  final bool isStudent;
  final Map<CourierPaper, String> papers;
  final CourierApplicationStatus status;
  final DateTime createdAt;
  final String rejectReason;
  final DateTime? reviewedAt;

  /// The applicant's sign-in email; the admin's list only.
  final String email;

  bool get isPending => status == CourierApplicationStatus.pending;

  @override
  List<Object?> get props => [
    id,
    vehicle,
    fullName,
    phone,
    address,
    city,
    age,
    isStudent,
    papers,
    status,
    createdAt,
    rejectReason,
    reviewedAt,
    email,
  ];
}
