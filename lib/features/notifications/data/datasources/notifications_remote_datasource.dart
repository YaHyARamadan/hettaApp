import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgresChangeEvent, RealtimeChannel, SupabaseClient;

/// API contract: GET /notifications with the `Accept-Language: ar|en`
/// header → [{id, type: offer|order|reward|welcome|restaurant|maintenance,
/// title, body, createdAt}], newest first.
abstract interface class NotificationsRemoteDataSource {
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  });

  /// Each notification the moment it is written for this user (or for
  /// everyone), in [languageCode].
  Stream<AppNotification> watchNew({required String languageCode});

  /// RPC register_device_token (migration 0034).
  Future<void> registerDevice(String token, {required String languageCode});

  /// RPC unregister_device_token (migration 0034).
  Future<void> unregisterDevice(String token);
}

AppNotification _fromJson(Map<String, dynamic> json) => AppNotification(
  id: '${json['id']}',
  type:
      NotificationType.values.asNameMap()['${json['type']}'] ??
      NotificationType.offer,
  title: '${json['title'] ?? ''}',
  body: '${json['body'] ?? ''}',
  createdAt:
      DateTime.tryParse('${json['createdAt'] ?? json['created_at']}')
          ?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0),
  orderId: json['order_id'] == null ? null : '${json['order_id']}',
);

final class NotificationsSupabaseDataSource
    implements NotificationsRemoteDataSource {
  const NotificationsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  }) => supabaseGuard(() async {
    final rows = await _client
        .from('notifications')
        .select(
          // `*` so the order link (migration 0018) comes along when the
          // database has it, and nothing breaks when it does not.
          '*,'
          '${SupabaseColumns.localized('title', languageCode)},'
          '${SupabaseColumns.localized('body', languageCode)}',
        )
        .order('created_at', ascending: false);
    return rows.map(_fromJson).toList();
  });

  @override
  Future<void> registerDevice(String token, {required String languageCode}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'register_device_token',
          params: {
            'token': token,
            'platform': 'android',
            'lang': languageCode.toLowerCase().startsWith('en') ? 'en' : 'ar',
          },
        ),
      );

  @override
  Future<void> unregisterDevice(String token) => supabaseGuard(
    () =>
        _client.rpc<void>('unregister_device_token', params: {'token': token}),
  );

  /// Supabase Realtime pushes new rows; row-level security keeps them to
  /// the user's own and the broadcast ones (migration 0018 publishes the
  /// table).
  @override
  Stream<AppNotification> watchNew({required String languageCode}) {
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    RealtimeChannel? channel;
    late final StreamController<AppNotification> controller;
    controller = StreamController<AppNotification>(
      onListen: () {
        channel = _client
            .channel('notifications-${DateTime.now().microsecondsSinceEpoch}')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'notifications',
              callback: (payload) {
                final Map<String, dynamic> row = payload.newRecord;
                controller.add(
                  _fromJson({
                    ...row,
                    'title': row[ar ? 'title_ar' : 'title_en'],
                    'body': row[ar ? 'body_ar' : 'body_en'],
                  }),
                );
              },
            )
            .subscribe();
      },
      onCancel: () async {
        final RealtimeChannel? open = channel;
        channel = null;
        if (open != null) await _client.removeChannel(open);
      },
    );
    return controller.stream;
  }
}
