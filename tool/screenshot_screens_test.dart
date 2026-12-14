import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:go_router/go_router.dart';

import 'dart:async';
// Takes screenshots of the customer screens with the test fakes, in Arabic
// and English, light and dark, for checking a design change by eye:
//
//   flutter test tool/screenshot_screens_test.dart
//
// The pictures go to build/screenshots/. The real font comes from Google
// Fonts at run time, which tests can't reach, so Windows' Segoe UI (it has
// Arabic) stands in for it. It lives outside test/ so the normal test run
// skips it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/reports.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/domain/repositories/admin_finance_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/delivery_pricing_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/wallet_settings_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/withdrawals_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/delivery_pricing_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/wallet_settings_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/withdrawals_card.dart';
import 'package:hetta/features/admin/presentation/admin_order/admin_order_screen.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:hetta/features/couriers/couriers.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:hetta/features/home/presentation/home/widgets/offers_carousel.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/rider/presentation/rider_active/rider_active_order_screen.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/rider_home_screen.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_card.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/rider_wallet_screen.dart';
import 'package:hetta/features/rider/presentation/rider_order/rider_order_screen.dart';
import 'package:hetta/features/rider/presentation/rider_orders/rider_orders_screen.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:hetta/features/splash/presentation/splash/splash_screen.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/widgets/rider_ratings_card.dart';
import 'package:hetta/features/rider/presentation/rider_stats/widgets/rider_stats_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/fakes/couriers_fake.dart';
import '../test/helpers/test_dependencies.dart';

const String _fonts = 'C:/Windows/Fonts';

Future<void> _loadFonts() async {
  Future<void> load(String family, String file) async {
    final FontLoader loader = FontLoader(family)
      ..addFont(File(file).readAsBytes().then((b) => ByteData.view(b.buffer)));
    await loader.load();
  }

  for (final (String weight, String file) in [
    ('regular', 'segoeui.ttf'),
    ('400', 'segoeui.ttf'),
    ('500', 'seguisb.ttf'),
    ('600', 'seguisb.ttf'),
    ('700', 'segoeuib.ttf'),
    ('800', 'segoeuib.ttf'),
  ]) {
    await load('IBMPlexSansArabic_$weight', '$_fonts/$file');
  }
  await load('IBMPlexSansArabic', '$_fonts/segoeui.ttf');
  // The test runs from <flutter>/bin/cache/...: walk up to the bin folder.
  Directory dir = File(Platform.resolvedExecutable).parent;
  while (!File(
    '${dir.path}/cache/artifacts/material_fonts/'
    'materialicons-regular.otf',
  ).existsSync()) {
    dir = dir.parent;
  }
  await load(
    'MaterialIcons',
    '${dir.path}/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
}

final GlobalKey _shot = GlobalKey();

/// The money settings the admin sees, without a server.
final class _Finance implements AdminFinanceRepository {
  @override
  Future<Either<Failure, DeliveryPricing>> getPricing() async => const Right(
    DeliveryPricing(
      baseInPiasters: 1000,
      perKmInPiasters: 500,
      minInPiasters: 1500,
      maxInPiasters: 6000,
    ),
  );

  @override
  Future<Either<Failure, WalletSettings>> getWalletSettings() async =>
      const Right(WalletSettings());

  @override
  Future<Either<Failure, List<WithdrawalRequest>>> getWithdrawals({
    bool pendingOnly = true,
  }) async => Right([
    WithdrawalRequest(
      id: '7',
      riderId: 'r1',
      riderName: 'Omar Hassan',
      riderPhone: '01000000000',
      amountInPiasters: 12000,
      balanceInPiasters: 12500,
      createdAt: DateTime(2026, 12, 8, 10, 30),
    ),
    WithdrawalRequest(
      id: '8',
      riderId: 'r2',
      riderName: 'Mahmoud Ali',
      amountInPiasters: 9000,
      balanceInPiasters: 4000,
      createdAt: DateTime(2026, 12, 8, 11, 5),
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _adminApp(String lang, Widget home) => RepaintBoundary(
  key: _shot,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.current,
    locale: Locale(lang),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

Future<void> _save(WidgetTester tester, String name) async {
  // Let pictures from the assets decode before the shot.
  await tester.runAsync(() async {
    for (final Element element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final File file = File('build/screenshots/$name.png')
      ..createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    AppAmbientMotion.enabled = false;
    // The map's tile cache asks for a folder; tests have no plugins.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    await _loadFonts();
  });
  tearDown(getIt.reset);

  for (final String lang in ['ar', 'en']) {
    for (final Brightness look in Brightness.values) {
      group('$lang ${look.name}', () {
        setUp(() async {
          SharedPreferences.setMockInitialValues({'onboarding_seen': true});
          await configureTestDependencies(signedIn: true);
          await getIt<LocaleCubit>().choose(lang);
          await getIt<ThemeModeCubit>().choose(
            look == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
          );
          // The app applies the look when it builds; the admin pages are
          // shot without it.
          AppColors.apply(look);
          OffersCarousel.autoPlay = false;
        });

        testWidgets('home', (tester) async {
          tester.view.physicalSize = const Size(390, 2300);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          await _save(tester, 'home_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('splash', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_adminApp(lang, const SplashScreen()));
          // Most of the way in: the logo and words are there, the line fills.
          for (int i = 0; i < 24; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          await _save(tester, 'splash_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 2));
        });

        testWidgets('categories', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(AppIcons.categories).last);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'categories_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('order page', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(AppIcons.orders).last);
          await tester.pump(const Duration(milliseconds: 900));
          await tester.pumpAndSettle();
          await _save(tester, 'orders_${lang}_${look.name}');
          for (final String id in ['12344', '12345']) {
            await tester.tap(find.textContaining(id).first);
            await tester.pump(const Duration(milliseconds: 900));
            await tester.pumpAndSettle();
            await _save(tester, 'order_${id}_${lang}_${look.name}');
            await tester.tap(find.byIcon(AppIcons.back).last);
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pumpAndSettle();
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 10));
        });

        testWidgets('order problem', (tester) async {
          tester.view.physicalSize = const Size(390, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _adminApp(lang, const OrderProblemScreen(orderId: '12344')),
          );
          await tester.pumpAndSettle();
          await _save(tester, 'order_problem_${lang}_${look.name}');
        });

        testWidgets('request', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          final Finder card = find.text(
            lang == 'ar' ? 'اطلب أي حاجة' : 'Order anything',
          );
          await tester.scrollUntilVisible(
            card,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(card);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'request_intro_${lang}_${look.name}');
          await tester.tap(find.text(lang == 'ar' ? 'تمام، فهمت' : 'Got it'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(lang == 'ar' ? 'ماركت' : 'Market'));
          await tester.pumpAndSettle();
          await _save(tester, 'request_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('store', (tester) async {
          tester.view.physicalSize = const Size(390, 1900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          for (final (String file, String en, String ar) in [
            ('store_grill', 'Hetta Grill', 'حتة جريل'),
            ('store_market', 'Corner Market', 'ماركت الناصية'),
          ]) {
            final Finder place = find.text(lang == 'ar' ? ar : en);
            await tester.scrollUntilVisible(
              place,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            await tester.tap(place);
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pumpAndSettle();
            await _save(tester, '${file}_${lang}_${look.name}');
            await tester.tap(find.byIcon(AppIcons.back));
            await tester.pumpAndSettle();
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('product', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          final Finder burger = find
              .text(lang == 'ar' ? 'برجر كلاسيك' : 'Classic Burger')
              .first;
          await tester.ensureVisible(burger);
          await tester.pumpAndSettle();
          await tester.tap(burger);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'product_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('cart', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          final Finder burger = find
              .text(lang == 'ar' ? 'برجر كلاسيك' : 'Classic Burger')
              .first;
          await tester.ensureVisible(burger);
          await tester.pumpAndSettle();
          await tester.tap(burger);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(AppButton).last);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          unawaited(getIt<GoRouter>().pushNamed(RouteNames.cart));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'cart_${lang}_${look.name}');
          await tester.tap(find.byType(AppButton).last);
          await tester.pump(const Duration(milliseconds: 900));
          await tester.pumpAndSettle();
          await _save(tester, 'checkout_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('pages', (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(AppIcons.profile).last);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'profile_${lang}_${look.name}');
          for (final String route in [
            RouteNames.favorites,
            RouteNames.offers,
            RouteNames.addresses,
            RouteNames.payment,
            RouteNames.notifications,
            RouteNames.editProfile,
          ]) {
            unawaited(getIt<GoRouter>().pushNamed(route));
            await tester.pump(const Duration(milliseconds: 600));
            await tester.pumpAndSettle();
            await _save(tester, 'page_${route}_${lang}_${look.name}');
            getIt<GoRouter>().pop();
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pumpAndSettle();
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('partner', (tester) async {
          tester.view.physicalSize = const Size(390, 1500);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RepaintBoundary(key: _shot, child: const HettaApp()),
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          await tester.tap(find.text(lang == 'ar' ? 'حسابي' : 'Profile').last);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          final Finder row = find.text(
            lang == 'ar' ? 'سجّل كشريك توصيل' : 'Register as a partner',
          );
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          await _save(tester, 'profile_${lang}_${look.name}');
          await tester.tap(row);
          await tester.pump(const Duration(milliseconds: 900));
          await tester.pumpAndSettle();
          await _save(tester, 'partner_intro_${lang}_${look.name}');
          await tester.tap(
            find.text(lang == 'ar' ? 'ابدأ التقديم' : 'Start my application'),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(lang == 'ar' ? 'موتوسيكل' : 'Motorcycle'));
          await tester.pumpAndSettle();
          await _save(tester, 'partner_form_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('partner review', (tester) async {
          tester.view.physicalSize = const Size(390, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final CouriersMockDataSource source =
              getIt<CouriersRemoteDataSource>() as CouriersMockDataSource;
          await source.submit(
            const CourierApplicationDraft(
              vehicle: CourierVehicle.motorcycle,
              fullName: 'Omar Said',
              phone: '01112345678',
              address: 'Sporting',
              city: 'Alexandria',
              age: 24,
              isStudent: true,
              papers: {
                CourierPaper.idFront: 'u/1.jpg',
                CourierPaper.idBack: 'u/2.jpg',
                CourierPaper.drivingLicense: 'u/3.jpg',
                CourierPaper.vehicleLicense: 'u/4.jpg',
              },
            ),
          );
          await tester.pumpWidget(
            RepaintBoundary(
              key: _shot,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.current,
                locale: Locale(lang),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(body: SafeArea(child: AdminCouriersTab())),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await _save(tester, 'admin_couriers_${lang}_${look.name}');
          await tester.tap(find.text('Omar Said'));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          await _save(tester, 'admin_courier_sheet_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        Future<void> shootRider(
          WidgetTester tester,
          String name,
          Widget page, {
          double height = 1400,
          bool riderLook = true,
        }) async {
          tester.view.physicalSize = Size(390, height);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _adminApp(
              lang,
              MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => getIt<RiderOrdersCubit>()..load(),
                  ),
                  BlocProvider(
                    create: (_) => getIt<RiderOnlineCubit>()..load(),
                  ),
                ],
                // The order chat keeps the app's own look, as its route does.
                child: riderLook
                    ? AppRoleScope(look: AppRoleLook.rider, child: page)
                    : page,
              ),
            ),
          );
          await tester.pumpAndSettle();
          await _save(tester, '${name}_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        }

        testWidgets('rider home', (tester) async {
          await shootRider(
            tester,
            'rider_home',
            const RiderHomeScreen(),
            height: 2000,
          );
        });

        testWidgets('rider orders', (tester) async {
          await shootRider(tester, 'rider_orders', const RiderOrdersScreen());
        });

        testWidgets('rider order page', (tester) async {
          await shootRider(
            tester,
            'rider_order',
            const RiderOrderScreen(orderId: '101'),
            height: 1700,
          );
        });

        testWidgets('rider order waiting on price', (tester) async {
          await shootRider(
            tester,
            'rider_order_waiting',
            const RiderOrderScreen(orderId: '103'),
            height: 1700,
          );
        });

        testWidgets('rider active order', (tester) async {
          await shootRider(
            tester,
            'rider_active',
            const RiderActiveOrderScreen(orderId: '104'),
            height: 900,
            riderLook: false,
          );
        });

        testWidgets('rider private order at the shop', (tester) async {
          await shootRider(
            tester,
            'rider_private',
            const RiderActiveOrderScreen(orderId: '106'),
            height: 900,
            riderLook: false,
          );
        });

        testWidgets('rider purchase sheet', (tester) async {
          tester.view.physicalSize = const Size(390, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _adminApp(
              lang,
              BlocProvider(
                create: (_) => getIt<RiderOrdersCubit>()..load(),
                child: const RiderActiveOrderScreen(orderId: '106'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(AppIcons.receipt).last);
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).last, '240');
          await tester.pumpAndSettle();
          await _save(tester, 'rider_purchase_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('rider stats', (tester) async {
          await shootRider(
            tester,
            'rider_stats',
            Scaffold(
              backgroundColor: AppColors.page,
              body: const SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      RiderStatsCard(),
                      SizedBox(height: 12),
                      RiderRatingsCard(),
                    ],
                  ),
                ),
              ),
            ),
            height: 420,
          );
        });

        testWidgets('rider wallet', (tester) async {
          await shootRider(
            tester,
            'rider_wallet',
            BlocProvider<RiderWalletCubit>(
              create: (_) => getIt<RiderWalletCubit>()..load(),
              child: const Scaffold(
                backgroundColor: AppColors.riderInk,
                body: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: RiderWalletCard(),
                  ),
                ),
              ),
            ),
            height: 520,
          );
        });

        testWidgets('rider wallet page', (tester) async {
          await shootRider(
            tester,
            'rider_wallet_page',
            const RiderWalletScreen(),
            height: 2600,
          );
        });

        testWidgets('admin order', (tester) async {
          tester.view.physicalSize = const Size(390, 2200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _adminApp(lang, const AdminOrderScreen(orderId: '12345')),
          );
          await tester.pumpAndSettle();
          await _save(tester, 'admin_order_${lang}_${look.name}');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        });

        testWidgets('admin wallet', (tester) async {
          tester.view.physicalSize = const Size(390, 820);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final _Finance finance = _Finance();
          await tester.pumpWidget(
            _adminApp(
              lang,
              MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => DeliveryPricingCubit(
                      GetDeliveryPricingUseCase(finance),
                      SaveDeliveryPricingUseCase(finance),
                    )..load(),
                  ),
                  BlocProvider(
                    create: (_) => WalletSettingsCubit(
                      GetWalletSettingsUseCase(finance),
                      SaveWalletSettingsUseCase(finance),
                    )..load(),
                  ),
                  BlocProvider(
                    create: (_) => WithdrawalsCubit(
                      GetWithdrawalsUseCase(finance),
                      DecideWithdrawalUseCase(finance),
                    )..load(),
                  ),
                ],
                child: const Scaffold(
                  body: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          WithdrawalsCard(),
                          DeliveryPricingCard(),
                          SizedBox(height: 8),
                          WalletSettingsCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await _save(tester, 'admin_wallet_${lang}_${look.name}');
        });
      });
    }
  }
}
