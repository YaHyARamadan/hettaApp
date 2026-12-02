import 'package:hetta/core/l10n/app_localizations.dart';

/// How long ago [date] was, as "Just now", "5m ago", "2h ago" or "3d ago",
/// in the largest whole unit. [now] is injectable for tests.
String timeAgo(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final Duration age = (now ?? DateTime.now()).difference(date);
  if (age.inMinutes < 1) return l10n.timeAgoNow;
  if (age.inHours < 1) return l10n.timeAgoMinutes(age.inMinutes);
  if (age.inDays < 1) return l10n.timeAgoHours(age.inHours);
  return l10n.timeAgoDays(age.inDays);
}
