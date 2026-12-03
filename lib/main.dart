import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/config/app_config.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;

Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Supabase runs only when env.json provides its URL and key; otherwise the
  // app uses the dev mock data sources.
  SupabaseClient? supabase;
  if (AppConfig.useSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
    supabase = Supabase.instance.client;
  }

  await configureDependencies(
    supabase: supabase,
    hasAccessToken: AppConfig.designPreview ? true : null,
    showSplash: !AppConfig.designPreview,
    useDeviceServices: !AppConfig.designPreview,
  );
  if (AppConfig.designPreview) {
    await getIt<LocalStorage>().setOnboardingSeen(true);
  }
  FlutterNativeSplash.remove();
  runApp(const HettaApp());
}
