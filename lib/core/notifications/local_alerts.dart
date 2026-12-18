import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows a system notification while the app runs, and reports taps on one.
final class LocalAlerts {
  LocalAlerts([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const String _channelId = 'hetta_updates';

  /// Sets up the channel. [onTap] gets the payload of a tapped alert.
  Future<void> init({required void Function(String payload) onTap}) async {
    if (_ready) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final String? payload = response.payload;
          if (payload != null && payload.isNotEmpty) onTap(payload);
        },
      );
      _ready = true;
      // The app was closed and the user opened it by tapping an alert.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final String? payload = launch?.notificationResponse?.payload;
      if ((launch?.didNotificationLaunchApp ?? false) &&
          payload != null &&
          payload.isNotEmpty) {
        onTap(payload);
      }
    } on Object {
      _ready = false;
    }
  }

  Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } on Object {
      // No permission: the alerts stay in the notifications page.
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
    required String channelName,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } on Object {
      // Shown on the notifications page anyway.
    }
  }
}
