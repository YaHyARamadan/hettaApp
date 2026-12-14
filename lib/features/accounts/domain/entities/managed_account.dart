import 'package:equatable/equatable.dart';

/// Whether an account may use the app. Suspended and banned accounts are
/// signed out and cannot order, take orders or send offers.
enum AccountStatus {
  active,
  suspended,
  banned;

  static AccountStatus parse(Object? value) => switch ('$value') {
    'suspended' => AccountStatus.suspended,
    'banned' => AccountStatus.banned,
    _ => AccountStatus.active,
  };

  String get wire => name;
}

/// An account as the admin manages it.
final class ManagedAccount extends Equatable {
  const ManagedAccount({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.status,
    required this.createdAt,
    this.statusReason = '',
    this.orders = 0,
    this.creditInPiasters = 0,
    this.reports = 0,
  });

  final String id;
  final String email;
  final String fullName;
  final String phone;

  /// customer, rider, support, merchant, manager or admin.
  final String role;
  final AccountStatus status;
  final String statusReason;
  final DateTime createdAt;

  /// Orders placed or delivered.
  final int orders;
  final int creditInPiasters;

  /// Money reports against the account (as a rider).
  final int reports;

  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [
    id,
    email,
    fullName,
    phone,
    role,
    status,
    statusReason,
    createdAt,
    orders,
    creditInPiasters,
    reports,
  ];
}
