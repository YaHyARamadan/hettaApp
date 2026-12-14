import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/notifications/notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:responsive_framework/responsive_framework.dart';

class HettaApp extends StatelessWidget {
  const HettaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The cart and the favorites are shared by every screen, so they are
    // provided above the router.
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartCubit>.value(value: getIt<CartCubit>()),
        BlocProvider<FavoritesCubit>.value(value: getIt<FavoritesCubit>()),
        BlocProvider<ThemeModeCubit>.value(value: getIt<ThemeModeCubit>()),
        BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, mode) {
          final Brightness brightness = switch (mode) {
            ThemeMode.light => Brightness.light,
            ThemeMode.dark => Brightness.dark,
            ThemeMode.system => MediaQuery.platformBrightnessOf(context),
          };
          // The neutrals follow the look; the key rebuilds every screen in it.
          AppColors.apply(brightness);
          // A language the user picked wins. Otherwise the phone's is used,
          // and Arabic is the fallback because it is listed first.
          final Locale? locale = context.watch<LocaleCubit>().state;
          return _app(locale, brightness);
        },
      ),
    );
  }

  Widget _app(Locale? locale, Brightness brightness) => MaterialApp.router(
    // A new look or language rebuilds every screen in it, so data loaded in
    // the old language is fetched again.
    key: ValueKey('$brightness-${locale?.languageCode}'),
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    theme: AppTheme.current,

    routerConfig: getIt<GoRouter>(),
    // Phones fill the screen; tablets and desktop get a centered column
    // the width of a phone instead of a stretched layout.
    builder: (context, child) => ResponsiveBreakpoints.builder(
      breakpoints: const [
        Breakpoint(start: 0, end: 480, name: MOBILE),
        Breakpoint(start: 481, end: 900, name: TABLET),
        Breakpoint(start: 901, end: double.infinity, name: DESKTOP),
      ],
      child: MaxWidthBox(
        maxWidth: 480,
        backgroundColor: AppColors.ink100,
        // Large system fonts stay readable without breaking cards.
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.3,
          child: LiveAlertsListener(child: child!),
        ),
      ),
    ),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      // Material, Cupertino and widget strings, plus the RTL direction.
      ...GlobalMaterialLocalizations.delegates,
    ],
  );
}
