import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/notifications/push_messages.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:hetta/features/notifications/domain/usecases/device_usecases.dart';
import 'package:hetta/features/notifications/presentation/live_alerts/push_device.dart';

/// Firebase on a test bench: [works] says whether it starts.
final class _Push implements PushMessages {
  _Push({this.works = true});

  final bool works;
  final List<String> topics = [];
  bool forgotten = false;

  @override
  Future<bool> start({
    required void Function(Map<String, String>) onTap,
  }) async => works;

  @override
  Future<String?> token() async => 'device-token-0123456789';

  @override
  Stream<String> get tokenChanges => const Stream.empty();

  @override
  Future<void> followEveryone(String languageCode) async =>
      topics.add(languageCode);

  @override
  Future<void> forget() async => forgotten = true;
}

final class _Devices implements NotificationsRepository {
  final Map<String, String> registered = {};

  @override
  Future<Either<Failure, Unit>> registerDevice(
    String token, {
    required String languageCode,
  }) async {
    registered[token] = languageCode;
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('signing in registers the device in the language used', () async {
    final _Push push = _Push();
    final _Devices devices = _Devices();
    final PushDevice device = PushDevice(push, RegisterDeviceUseCase(devices));
    await device.start(open: (_) {}, role: () => 'customer');

    await device.signedIn('en');
    expect(devices.registered, {'device-token-0123456789': 'en'});
    expect(push.topics, ['en']);

    await device.signedOut();
    expect(push.forgotten, isTrue);
  });

  test('without Firebase nothing is registered', () async {
    final _Push push = _Push(works: false);
    final _Devices devices = _Devices();
    final PushDevice device = PushDevice(push, RegisterDeviceUseCase(devices));
    await device.start(open: (_) {}, role: () => 'customer');

    await device.signedIn('ar');
    await device.signedOut();
    expect(device.active, isFalse);
    expect(devices.registered, isEmpty);
    expect(push.forgotten, isFalse);
  });

  test('a tapped push opens the page it is about', () {
    expect(
      pushLocation({'type': 'order', 'order_id': '12'}),
      '/orders/details/12',
    );
    expect(pushLocation({'type': 'wallet'}, role: 'rider'), '/rider/wallet');
    expect(pushLocation({'type': 'offer', 'order_id': ''}), '/offers');
    expect(pushLocation({}), '/offers');
  });
}
