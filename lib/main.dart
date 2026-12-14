import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/config/app_config.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/widgets/startup_error_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;

Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // An error outside a widget (a stream, a timer) is logged instead of
  // taking the app down in a release build.
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };

  await _start();
}

/// Starts the app. Whatever fails here, the native splash is removed and the
/// user sees a screen with a retry, never a splash that stays forever.
Future<void> _start() async {
  try {
    // The backend is Supabase. Run with `--dart-define-from-file=env.json`
    // (see env.example.json); without it the app stops here with a clear
    // error instead of pretending to work.
    AppConfig.requireSupabase();
    if (!_supabaseReady) {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
      );
      _supabaseReady = true;
    }
    await getIt.reset();
    await configureDependencies(supabase: Supabase.instance.client);
    runApp(const HettaApp());
  } on Object catch (error, stack) {
    debugPrint('Start-up failed: $error\n$stack');
    runApp(StartupErrorApp(onRetry: _start));
  } finally {
    FlutterNativeSplash.remove();
  }
}

bool _supabaseReady = false;
