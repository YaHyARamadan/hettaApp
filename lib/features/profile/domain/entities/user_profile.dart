import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

final class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.avatarUrl = '',
    this.isPlus = false,
    this.role = UserRole.customer,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;

  /// A HETTA Plus member: free delivery on every order.
  final bool isPlus;

  /// Customer, admin or rider; staff get their dashboard from the profile.
  final UserRole role;

  UserProfile copyWith({String? fullName, String? phone, String? avatarUrl}) =>
      UserProfile(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email,
        phone: phone ?? this.phone,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isPlus: isPlus,
        role: role,
      );

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    avatarUrl,
    isPlus,
    role,
  ];
}
