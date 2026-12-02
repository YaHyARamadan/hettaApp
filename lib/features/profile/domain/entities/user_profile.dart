import 'package:equatable/equatable.dart';

final class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.avatarUrl = '',
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;

  UserProfile copyWith({String? fullName, String? phone}) => UserProfile(
    id: id,
    fullName: fullName ?? this.fullName,
    email: email,
    phone: phone ?? this.phone,
    avatarUrl: avatarUrl,
  );

  @override
  List<Object?> get props => [id, fullName, email, phone, avatarUrl];
}
