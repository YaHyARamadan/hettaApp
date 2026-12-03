/// Build-time configuration, passed with
/// `flutter run --dart-define-from-file=env.json` (see env.example.json).
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Stops the app at start-up when the Supabase settings are missing.
  static void requireSupabase() {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY are not set. Run with '
        '--dart-define-from-file=env.json (copy env.example.json).',
      );
    }
  }
}
