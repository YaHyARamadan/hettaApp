import 'dart:async';

import 'package:hetta/core/notifications/push_messages.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/domain/usecases/device_usecases.dart';
import 'package:hetta/features/notifications/presentation/live_alerts/notification_location.dart';

/// Ties this device's push token to whoever is signed in.
final class PushDevice {
  PushDevice(this._push, this._register);

  final PushMessages _push;
  final RegisterDeviceUseCase _register;
  StreamSubscription<String>? _refresh;
  bool _active = false;

  /// True once Firebase runs here: pushes then cover the app in the
  /// background, so the in-app alerts only show while it is open.
  bool get active => _active;

  Future<void> start({
    required void Function(String location) open,
    required String Function() role,
  }) async {
    _active = await _push.start(
      onTap: (data) => open(pushLocation(data, role: role())),
    );
  }

  /// After signing in, or when the language changes.
  Future<void> signedIn(String languageCode) async {
    if (!_active) return;
    await _push.followEveryone(languageCode);
    final String? token = await _push.token();
    if (token != null) await _register(token, languageCode: languageCode);
    await _refresh?.cancel();
    _refresh = _push.tokenChanges.listen(
      (fresh) => unawaited(_register(fresh, languageCode: languageCode)),
    );
  }

  /// After signing out: the old token stops working.
  Future<void> signedOut() async {
    await _refresh?.cancel();
    _refresh = null;
    if (_active) await _push.forget();
  }

  Future<void> dispose() async => _refresh?.cancel();
}

/// The page a tapped push opens, from the data the "push" function sends
/// ({id, type, order_id}).
String pushLocation(Map<String, String> data, {String role = 'customer'}) {
  final String orderId = data['order_id'] ?? '';
  return notificationLocation(
    AppNotification(
      id: data['id'] ?? '',
      type:
          NotificationType.values.asNameMap()[data['type']] ??
          NotificationType.offer,
      title: '',
      body: '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      orderId: orderId.isEmpty ? null : orderId,
    ),
    role: role,
  );
}
