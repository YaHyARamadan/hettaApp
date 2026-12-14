import 'package:equatable/equatable.dart';

enum NotificationType {
  offer,
  order,
  reward,
  welcome,
  restaurant,
  maintenance,

  /// "How was your rider?" after a delivery.
  rate,

  /// A new report for customer service, or their reply to a customer.
  support,

  /// The answer to the customer's partner application.
  partner,

  /// A partner application waiting for the main admin.
  review,

  /// The rider's wallet: at the limit, or a withdrawal asked or decided.
  wallet,
}

/// A message to the user. Named AppNotification because Flutter already has
/// a Notification class.
final class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;

  /// The order it is about, when there is one.
  final String? orderId;

  @override
  List<Object?> get props => [id, type, title, body, createdAt, orderId];
}
