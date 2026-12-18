import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/notifications/local_alerts.dart';
import 'package:hetta/features/notifications/data/notifications_service.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/live_alerts/notification_location.dart';
import 'package:hetta/features/notifications/presentation/live_alerts/push_device.dart';
import 'package:material_ui/material_ui.dart';

/// While someone is signed in, every new notification for them (an order
/// step, "rate your rider", a new report for customer service...) pops up as
/// a system notification; tapping it opens the page it is about.
///
/// With the app closed, Firebase Cloud Messaging brings the same message
/// ([PushDevice]); a build without Firebase keeps the in-app alerts only.
class LiveAlertsListener extends StatefulWidget {
  const LiveAlertsListener({super.key, required this.child});

  final Widget child;

  /// Off in widget tests: there is no realtime server or plugin there.
  static bool enabled = true;

  @override
  State<LiveAlertsListener> createState() => _LiveAlertsListenerState();
}

class _LiveAlertsListenerState extends State<LiveAlertsListener> {
  late final AuthSession _session = AppServices.session;
  late final LocalAlerts _alerts = LocalAlerts();
  late final PushDevice _push = PushDevice();
  final NotificationsService _notifications = NotificationsService();
  StreamSubscription<AppNotification>? _subscription;

  @override
  void initState() {
    super.initState();
    if (!LiveAlertsListener.enabled) return;
    _session.addListener(_sync);
    unawaited(
      _alerts.init(onTap: (location) => AppServices.router.go(location)),
    );
    unawaited(_startPush());
  }

  Future<void> _startPush() async {
    await _push.start(
      open: (location) => AppServices.router.go(location),
      role: () => _session.role,
    );
    if (!mounted) return;
    _sync();
  }

  String get _languageCode =>
      AppServices.storage.getLocale() ??
      PlatformDispatcher.instance.locale.languageCode;

  void _sync() {
    if (_session.isSignedIn && _subscription == null) {
      unawaited(_alerts.requestPermission());
      _subscription = _notifications
          .watchNew(languageCode: _languageCode)
          .listen(_show, onError: (Object _) {});
      unawaited(_push.signedIn(_languageCode));
    } else if (!_session.isSignedIn && _subscription != null) {
      unawaited(_subscription?.cancel());
      _subscription = null;
      unawaited(_push.signedOut());
    }
  }

  void _show(AppNotification notification) {
    // In the background the push shows it already.
    final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
    if (_push.active && state != AppLifecycleState.resumed) return;
    final AppLocalizations l10n = lookupAppLocalizations(
      Locale(_languageCode == 'en' ? 'en' : 'ar'),
    );
    unawaited(
      _alerts.show(
        id: int.tryParse(notification.id) ?? notification.hashCode,
        title: notification.title,
        body: notification.body,
        payload: notificationLocation(notification, role: _session.role),
        channelName: l10n.notificationsChannel,
      ),
    );
  }

  @override
  void dispose() {
    _session.removeListener(_sync);
    unawaited(_subscription?.cancel());
    unawaited(_push.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
