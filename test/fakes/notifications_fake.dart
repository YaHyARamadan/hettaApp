import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/data/datasources/notifications_remote_datasource.dart';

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
      AppNotification(
        id: '7',
        type: NotificationType.wallet,
        title: ar ? 'السحب اتصرف' : 'Withdrawal paid',
        body: ar
            ? 'اتصرفلك 50 ج.م من محفظتك.'
            : 'EGP 50 was paid from your wallet.',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  @override
  Stream<AppNotification> watchNew({required String languageCode}) =>
      const Stream.empty();

  @override
  Future<void> registerDevice(
    String token, {
    required String languageCode,
  }) async {}

  @override
  Future<void> unregisterDevice(String token) async {}
}
