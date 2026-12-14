import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_countdown.dart';

void main() {
  test('the time left reads as minutes and seconds, never below zero', () {
    expect(
      RiderCountdown.format(const Duration(minutes: 9, seconds: 5)),
      '9:05',
    );
    expect(RiderCountdown.format(const Duration(seconds: 59)), '0:59');
    expect(RiderCountdown.format(const Duration(minutes: 10)), '10:00');
    expect(RiderCountdown.format(const Duration(seconds: -3)), '0:00');
  });
}
