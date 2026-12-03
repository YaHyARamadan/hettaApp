import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

/// What an admin fills in to open an account for a rider or an admin.
final class NewStaffAccount extends Equatable {
  const NewStaffAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.role = UserRole.rider,
  });

  final String name;
  final String email;
  final String phone;
  final String password;
  final UserRole role;

  @override
  List<Object?> get props => [name, email, phone, password, role];
}
