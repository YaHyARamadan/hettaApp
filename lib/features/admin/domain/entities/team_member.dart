import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

/// Someone who works with the shop: an admin or a rider.
final class TeamMember extends Equatable {
  const TeamMember({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
  });

  final String id;
  final String email;
  final String name;
  final String phone;
  final UserRole role;

  @override
  List<Object?> get props => [id, email, name, phone, role];
}
