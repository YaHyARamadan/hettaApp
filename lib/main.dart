import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/config/app_config.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;

Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // The backend is Supabase. Run with `--dart-define-from-file=env.json`
  // (see env.example.json); without it the app stops here with a clear error
  // instead of pretending to work.
  AppConfig.requireSupabase();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  await configureDependencies(supabase: Supabase.instance.client);
  FlutterNativeSplash.remove();
  runApp(const HettaApp());
}
