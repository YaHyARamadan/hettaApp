import 'package:equatable/equatable.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';

/// A new application as the customer filled it in, checked and trimmed.
/// [papers] holds the uploaded pictures' storage paths.
final class CourierApplicationDraft extends Equatable {
  const CourierApplicationDraft({
    required this.vehicle,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.city,
    required this.age,
    required this.isStudent,
    required this.papers,
  });

  final CourierVehicle vehicle;
  final String fullName;
  final String phone;
  final String address;
  final String city;
  final int age;
  final bool isStudent;
  final Map<CourierPaper, String> papers;

  @override
  List<Object?> get props => [
    vehicle,
    fullName,
    phone,
    address,
    city,
    age,
    isStudent,
    papers,
  ];
}
