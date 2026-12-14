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
    this.activeOrders = 0,
    this.deliveredToday = 0,
    this.deliveredTotal = 0,
    this.extraFeesInPiasters = 0,
    this.isSuperAdmin = false,
  });

  final String id;
  final String email;
  final String name;
  final String phone;
  final UserRole role;

  /// Riders only: deliveries in progress and delivered since midnight.
  final int activeOrders;
  final int deliveredToday;
  final int deliveredTotal;

  /// Extra fees customers accepted on delivered orders.
  final int extraFeesInPiasters;

  /// The app's owner: nobody can change or remove them from the app.
  final bool isSuperAdmin;

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    phone,
    role,
    activeOrders,
    deliveredToday,
    deliveredTotal,
    extraFeesInPiasters,
    isSuperAdmin,
  ];
}
