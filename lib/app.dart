import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:material_ui/material_ui.dart';

class HettaApp extends StatelessWidget {
  const HettaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // A locale the user picked wins. Otherwise the device locale is used, and
    // Arabic is the fallback because it is listed first.
    final String? savedLocale = getIt<LocalStorage>().getLocale();

    // The cart and the favorites are shared by every screen, so they are
    // provided above the router.
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartCubit>.value(value: getIt<CartCubit>()),
        BlocProvider<FavoritesCubit>.value(value: getIt<FavoritesCubit>()),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: AppTheme.light,

        routerConfig: getIt<GoRouter>(),
        locale: savedLocale == null ? null : Locale(savedLocale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // Material, Cupertino and widget strings, plus the RTL direction.
          ...GlobalMaterialLocalizations.delegates,
        ],
      ),
    );
  }
}
