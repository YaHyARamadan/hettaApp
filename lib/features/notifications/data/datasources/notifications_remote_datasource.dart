import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// API contract: GET /notifications with the `Accept-Language: ar|en`
/// header → [{id, type: offer|order|reward|welcome|restaurant|maintenance,
/// title, body, createdAt}], newest first.
abstract interface class NotificationsRemoteDataSource {
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  });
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
          'id,type,created_at,'
          '${SupabaseColumns.localized('title', languageCode)},'
          '${SupabaseColumns.localized('body', languageCode)}',
        )
        .order('created_at', ascending: false);
    return rows.map(_fromJson).toList();
  });
}
