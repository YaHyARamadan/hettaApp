import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/l10n/app_localizations_en.dart';
import 'package:hetta/core/utils/time_ago.dart';

void main() {
  final AppLocalizationsEn l10n = AppLocalizationsEn();
  final DateTime now = DateTime(2026, 12, 2, 12);

  String ago(Duration age) => timeAgo(l10n, now.subtract(age), now: now);

  test('under a minute reads "just now"', () {
    expect(ago(const Duration(seconds: 20)), 'Just now');
  });

  test('minutes, hours and days use the largest whole unit', () {
    expect(ago(const Duration(minutes: 5)), '5m ago');
    expect(ago(const Duration(minutes: 59)), '59m ago');
    expect(ago(const Duration(hours: 2, minutes: 30)), '2h ago');
    expect(ago(const Duration(hours: 23)), '23h ago');
    expect(ago(const Duration(days: 3, hours: 5)), '3d ago');
  });

  test('a time in the future reads "just now"', () {
    expect(ago(const Duration(minutes: -10)), 'Just now');
  });
}
