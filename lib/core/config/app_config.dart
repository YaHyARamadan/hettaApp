/// Build-time configuration, passed with
/// `flutter run --dart-define-from-file=env.json` (see env.example.json).
///
/// Without Supabase values the app runs on the dev mock data sources.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get useSupabase =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
