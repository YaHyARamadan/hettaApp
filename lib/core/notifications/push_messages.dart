import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Pushes from Firebase Cloud Messaging: they reach the phone with the app
/// closed. The "push" Edge Function sends them (migration 0034).
abstract interface class PushMessages {
  /// Sets Firebase up. False when it cannot run here (no
  /// google-services.json in the build, no Play services): the app then
  /// works as before, with alerts only while it runs.
  /// [onTap] gets the data of a push the user tapped.
  Future<bool> start({required void Function(Map<String, String>) onTap});

  /// This device's token, or null when there is none yet.
  Future<String?> token();

  /// A new token, when Firebase replaces the old one.
  Stream<String> get tokenChanges;

  /// Follows the messages to everyone in [languageCode] only.
  Future<void> followEveryone(String languageCode);

  /// Drops the token: the server forgets this device at its next send.
  Future<void> forget();
}

/// [PushMessages] on firebase_messaging. It keeps the classic FCM token
/// (getToken, onTokenRefresh, deleteToken): the "push" function sends to it
/// with HTTP v1 `message.token`. The newer register()/onRegistered gives an
/// installation id instead, which that target does not take.
/// Every call swallows plugin errors:
/// a missing push never breaks the app.
final class FirebasePushMessages implements PushMessages {
  bool _ready = false;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<bool> start({
    required void Function(Map<String, String>) onTap,
  }) async {
    if (_ready) return true;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      await _messaging.requestPermission();
      FirebaseMessaging.onMessageOpenedApp.listen((m) => onTap(_data(m)));
      final RemoteMessage? first = await _messaging.getInitialMessage();
      if (first != null) onTap(_data(first));
      _ready = true;
    } on Object {
      _ready = false;
    }
    return _ready;
  }

  static Map<String, String> _data(RemoteMessage message) =>
      message.data.map((key, value) => MapEntry(key, '$value'));

  @override
  Future<String?> token() async {
    if (!_ready) return null;
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Object {
      return null;
    }
  }

  @override
  Stream<String> get tokenChanges =>
      // ignore: deprecated_member_use
      _ready ? _messaging.onTokenRefresh : const Stream.empty();

  @override
  Future<void> followEveryone(String languageCode) async {
    if (!_ready) return;
    final String lang = languageCode.startsWith('en') ? 'en' : 'ar';
    try {
      await _messaging.subscribeToTopic('all-$lang');
      await _messaging.unsubscribeFromTopic(
        'all-${lang == 'en' ? 'ar' : 'en'}',
      );
    } on Object {
      // Retried on the next start.
    }
  }

  @override
  Future<void> forget() async {
    if (!_ready) return;
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } on Object {
      // The server drops the token when a send to it fails.
    }
  }
}
