import 'package:hetta/features/notifications/domain/entities/app_notification.dart';

/// The page a tapped alert opens. [role] picks the wallet's page: the
/// money tab for admins and managers, the account page for riders.
String notificationLocation(
  AppNotification notification, {
  String role = 'customer',
}) {
  final String? orderId = notification.orderId;
  return switch (notification.type) {
    NotificationType.rate when orderId != null =>
      '/orders/details/$orderId?rate=1',
    NotificationType.order when orderId != null => '/orders/details/$orderId',
    NotificationType.support => '/reports',
    NotificationType.partner => '/partner',
    NotificationType.review => '/admin',
    NotificationType.wallet when role == 'admin' || role == 'manager' =>
      '/admin',
    NotificationType.wallet when role == 'rider' => '/rider/wallet',
    NotificationType.wallet => '/profile',
    NotificationType.offer || NotificationType.reward => '/offers',
    _ => '/notifications',
  };
}
