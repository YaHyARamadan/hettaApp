import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone, WhatsApp, the mail app, maps and the share sheet. Each
/// returns whether something was opened, so the caller can tell the user
/// when it was not.
abstract final class ExternalLinks {
  static Future<bool> call(String phone) =>
      _open(Uri(scheme: 'tel', path: phone));

  static Future<bool> email(String address) =>
      _open(Uri(scheme: 'mailto', path: address));

  /// [phone] in international form; spaces, dashes and a leading + are
  /// stripped for the wa.me link.
  static Future<bool> whatsApp(String phone) => _open(
    Uri.https('wa.me', '/${phone.replaceAll(RegExp(r'[^0-9]'), '')}'),
    mode: LaunchMode.externalApplication,
  );

  /// Turn-by-turn directions in Google Maps (the app when installed).
  static Future<bool> directions({
    double? latitude,
    double? longitude,
    String address = '',
  }) => _open(
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': latitude != null && longitude != null
          ? '$latitude,$longitude'
          : address,
      'travelmode': 'driving',
    }),
    mode: LaunchMode.externalApplication,
  );

  /// A Google Maps link to a point, for sharing a place.
  static Uri mapLink(double latitude, double longitude) => Uri.https(
    'www.google.com',
    '/maps/search/',
    {'api': '1', 'query': '$latitude,$longitude'},
  );

  /// The phone's share sheet with [text].
  static Future<bool> share(String text) async {
    try {
      final ShareResult result = await SharePlus.instance.share(
        ShareParams(text: text),
      );
      return result.status != ShareResultStatus.unavailable;
    } on Exception {
      return false;
    }
  }

  /// The whole way in Google Maps: from the first stop, through the middle
  /// ones, to the last ([stops] as latitude/longitude pairs).
  static Future<bool> route(List<(double, double)> stops) {
    if (stops.isEmpty) return Future.value(false);
    String at((double, double) p) => '${p.$1},${p.$2}';
    return _open(
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        if (stops.length > 1) 'origin': at(stops.first),
        'destination': at(stops.last),
        if (stops.length > 2)
          'waypoints': stops.sublist(1, stops.length - 1).map(at).join('|'),
        'travelmode': 'driving',
      }),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<bool> _open(
    Uri uri, {
    LaunchMode mode = LaunchMode.platformDefault,
  }) async {
    try {
      return await launchUrl(uri, mode: mode);
    } on Exception {
      return false;
    }
  }
}
