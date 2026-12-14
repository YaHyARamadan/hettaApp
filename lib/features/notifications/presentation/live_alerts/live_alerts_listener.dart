import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/notifications/local_alerts.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/domain/usecases/get_notifications_usecase.dart';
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
  late final AuthSession _session = getIt<AuthSession>();
  late final LocalAlerts _alerts = getIt<LocalAlerts>();
  late final PushDevice _push = getIt<PushDevice>();
  StreamSubscription<AppNotification>? _subscription;

  @override
  void initState() {
    super.initState();
    if (!LiveAlertsListener.enabled) return;
    _session.addListener(_sync);
    unawaited(
      _alerts.init(onTap: (location) => getIt<GoRouter>().go(location)),
    );
    unawaited(_startPush());
  }

  Future<void> _startPush() async {
    await _push.start(
      open: (location) => getIt<GoRouter>().go(location),
      role: () => _session.role,
    );
    if (!mounted) return;
    _sync();
  }

  String get _languageCode =>
      getIt<LocalStorage>().getLocale() ??
      PlatformDispatcher.instance.locale.languageCode;

  void _sync() {
    if (_session.isSignedIn && _subscription == null) {
      unawaited(_alerts.requestPermission());
      _subscription = getIt<WatchNotificationsUseCase>()(
        languageCode: _languageCode,
      ).listen(_show, onError: (Object _) {});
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
