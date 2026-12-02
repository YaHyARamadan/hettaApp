import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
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

final class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.notifications,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Notifications response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map) _fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}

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

/// Dev-only notifications, dated relative to now so they always read
/// "2h ago", "1d ago" like the design.
final class NotificationsMockDataSource
    implements NotificationsRemoteDataSource {
  const NotificationsMockDataSource({
    this.delay = const Duration(milliseconds: 300),
  });

  final Duration delay;

  @override
  Future<List<AppNotification>> getNotifications({
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    final DateTime now = DateTime.now();
    return [
      AppNotification(
        id: '1',
        type: NotificationType.offer,
        title: ar ? 'عرض خاص!' : 'Special Offer!',
        body: ar
            ? 'خصم 50% على وجباتك المفضلة!'
            : 'Get 50% OFF on your favorite meals!',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: '2',
        type: NotificationType.order,
        title: ar ? 'طلبك في الطريق!' : 'Your order is on the way!',
        body: ar ? 'هيوصل خلال 15 دقيقة تقريباً' : 'Arriving in about 15 min',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      AppNotification(
        id: '3',
        type: NotificationType.reward,
        title: ar ? 'معاك مكافأة!' : "You've got a reward!",
        body: ar
            ? 'خصم 30 جنيه على طلبك الجاي'
            : 'Enjoy EGP 30 off on your next order',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: '4',
        type: NotificationType.welcome,
        title: ar ? 'أهلاً بيك في حتة!' : 'Welcome to HETTA!',
        body: ar ? 'شكراً إنك انضميت لينا.' : 'Thanks for joining us.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      AppNotification(
        id: '5',
        type: NotificationType.restaurant,
        title: ar ? 'مطاعم جديدة!' : 'New Restaurants!',
        body: ar ? 'اكتشف أماكن جديدة جنبك.' : 'Discover new places near you.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      AppNotification(
        id: '6',
        type: NotificationType.maintenance,
        title: ar ? 'صيانة مجدولة' : 'Scheduled Maintenance',
        body: ar
            ? 'هنكون offline للصيانة بكرة من 2 لـ 4 الفجر.'
            : "We'll be offline for maintenance tomorrow 2 AM – 4 AM.",
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }
}
