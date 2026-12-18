import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Pushes from Firebase Cloud Messaging: they reach the phone with the app
/// closed. Every call swallows plugin errors so a missing push never breaks the app.
final class PushMessages {
  bool _ready = false;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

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

  Future<String?> token() async {
    if (!_ready) return null;
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Object {
      return null;
    }
  }

  Stream<String> get tokenChanges =>
      // ignore: deprecated_member_use
      _ready ? _messaging.onTokenRefresh : const Stream.empty();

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
