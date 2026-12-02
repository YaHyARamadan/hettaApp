import 'package:equatable/equatable.dart';

enum NotificationType { offer, order, reward, welcome, restaurant, maintenance }

/// A message to the user. Named AppNotification because Flutter already has
/// a Notification class.
final class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, type, title, body, createdAt];
}
