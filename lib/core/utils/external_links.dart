import 'package:url_launcher/url_launcher.dart';

/// Opens the phone, WhatsApp and the mail app. Each returns whether
/// something was opened, so the caller can tell the user when it was not.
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
