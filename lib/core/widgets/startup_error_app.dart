import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Shown when the app cannot start (no connection to the backend, storage
/// that cannot open). It runs before the localizations load, so its few
/// words are in both languages, and it offers a retry instead of leaving the
/// user on the native splash forever.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.wifiOff, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'تعذّر تشغيل التطبيق. تأكد من الإنترنت وحاول تاني.\n'
                  'The app could not start. Check your connection and '
                  'try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('حاول تاني · Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
