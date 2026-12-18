import 'dart:async';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgresChangeEvent, RealtimeChannel;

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

class NotificationsService {
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  }) => supabaseGuard(() async {
    final rows = await AppServices.supabase
        .from('notifications')
        .select(
          '*,'
          '${SupabaseColumns.localized('title', languageCode)},'
          '${SupabaseColumns.localized('body', languageCode)}',
        )
        .order('created_at', ascending: false);
    return rows.map(_fromJson).toList();
  });

  Future<void> registerDevice(String token, {required String languageCode}) =>
      supabaseGuard(
        () => AppServices.supabase.rpc<void>(
          'register_device_token',
          params: {
            'token': token,
            'platform': 'android',
            'lang': languageCode.toLowerCase().startsWith('en') ? 'en' : 'ar',
          },
        ),
      );

  Future<void> unregisterDevice(String token) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'unregister_device_token',
      params: {'token': token},
    ),
  );

  Stream<AppNotification> watchNew({required String languageCode}) {
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    RealtimeChannel? channel;
    late final StreamController<AppNotification> controller;
    controller = StreamController<AppNotification>(
      onListen: () {
        channel = AppServices.supabase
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
        if (open != null) await AppServices.supabase.removeChannel(open);
      },
    );
    return controller.stream;
  }
}
