import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:hetta/core/widgets/app_role_scope.dart';
import 'package:hetta/features/admin/presentation/admin_order/admin_order_screen.dart';
import 'package:hetta/features/couriers/couriers.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:hetta/features/rider/presentation/rider_active/rider_active_order_screen.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/rider_home_screen.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/rider_wallet_screen.dart';
import 'package:hetta/features/rider/presentation/rider_order/rider_order_screen.dart';
import 'package:hetta/features/rider/presentation/rider_orders/rider_orders_screen.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/couriers_fake.dart';
import '../helpers/test_dependencies.dart';

/// Reads every piece of text on the main screens in the dark look and checks
/// it against the color actually painted behind it (WCAG 2.1 contrast:
/// 4.5:1 for body text, 3:1 for large text). Text over photos or gradients
/// is skipped: its background is not a single color.
void main() {
  tearDown(getIt.reset);

  for (final Brightness look in Brightness.values) {
    group('signed in, ${look.name} look', () {
      // The dependencies are set up outside the test's fake clock: the
      // Supabase client starts a refresh timer there.
      setUp(() async {
        SharedPreferences.setMockInitialValues({'onboarding_seen': true});
        await configureTestDependencies(signedIn: true);
        await getIt<ThemeModeCubit>().choose(
          look == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        );
      });

      testWidgets('customer screens are readable', (tester) async {
        tester.view.physicalSize = const Size(390, 844) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const HettaApp());
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pumpAndSettle();

        final Set<String> problems = {...lowContrast(tester, 'Home')};
        for (final String tab in ['Categories', 'Orders', 'Profile']) {
          await tester.tap(find.text(tab).last);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          problems.addAll(lowContrast(tester, tab));
        }
        await settleAway(tester);
        expect(problems, isEmpty, reason: problems.join(' | '));
      });

      testWidgets('restaurant pages are readable', (tester) async {
        tester.view.physicalSize = const Size(390, 844) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const HettaApp());
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pumpAndSettle();

        final Set<String> problems = {};
        // A full page (cover, pictures, amenities) and a bare one.
        for (final String place in ['Hetta Grill', 'Corner Market']) {
          await tester.scrollUntilVisible(
            find.text(place),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(place));
          await tester.pumpAndSettle();
          problems.addAll(lowContrast(tester, place));
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -700),
          );
          await tester.pumpAndSettle();
          problems.addAll(lowContrast(tester, '$place, scrolled'));
          await tester.tap(find.byIcon(AppIcons.back));
          await tester.pumpAndSettle();
        }
        await settleAway(tester);
        expect(problems, isEmpty, reason: problems.join(' | '));
      });

      testWidgets('the partner pages are readable', (tester) async {
        tester.view.physicalSize = const Size(390, 844) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const HettaApp());
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profile').last);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Register as a partner'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Register as a partner'));
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pumpAndSettle();
        final Set<String> problems = {...lowContrast(tester, 'Partner')};
        await tester.tap(find.text('Start my application'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Motorcycle'));
        await tester.pumpAndSettle();
        problems.addAll(lowContrast(tester, 'Partner form'));

        // The main admin's side, with one application waiting.
        await settleAway(tester);
        final CouriersMockDataSource source =
            getIt<CouriersRemoteDataSource>() as CouriersMockDataSource;
        await source.submit(
          const CourierApplicationDraft(
            vehicle: CourierVehicle.car,
            fullName: 'Omar Said',
            phone: '01112345678',
            address: 'Sporting',
            city: 'Alexandria',
            age: 30,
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
          MaterialApp(
            theme: AppTheme.current,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: AdminCouriersTab()),
          ),
        );
        await tester.pumpAndSettle();
        problems.addAll(lowContrast(tester, 'Partner requests'));
        await tester.tap(find.text('Omar Said'));
        await tester.pumpAndSettle();
        problems.addAll(lowContrast(tester, 'Partner request'));
        await settleAway(tester);
        expect(problems, isEmpty, reason: problems.join(' | '));
      });

      testWidgets('the admin order page is readable', (tester) async {
        tester.view.physicalSize = const Size(390, 2600) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        // The app applies the look when it builds; this page is pumped alone.
        AppColors.apply(look);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.current,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AdminOrderScreen(orderId: '12345'),
          ),
        );
        await tester.pumpAndSettle();
        // The header sits on the navy band (checked by eye in the shots).
        final List<String> problems = lowContrast(
          tester,
          'Admin order',
          skipInside: {'AppBackHeader'},
        );
        await settleAway(tester);
        expect(problems, isEmpty, reason: problems.join(' | '));
      });

      testWidgets('the rider pages are readable', (tester) async {
        tester.view.physicalSize = const Size(390, 1700) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        // The map's tile cache asks for a folder; tests have no plugins.
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
        AppColors.apply(look);
        final Set<String> problems = {};
        for (final (String name, Widget page, bool riderLook) in [
          ('Rider home', const RiderHomeScreen(), true),
          ('Rider orders', const RiderOrdersScreen(), true),
          ('Rider order', const RiderOrderScreen(orderId: '101'), true),
          ('Rider price', const RiderOrderScreen(orderId: '103'), true),
          ('Rider active', const RiderActiveOrderScreen(orderId: '104'), false),
          ('Rider wallet', const RiderWalletScreen(), true),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.current,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => getIt<RiderOrdersCubit>()..load(),
                  ),
                  BlocProvider(
                    create: (_) => getIt<RiderOnlineCubit>()..load(),
                  ),
                ],
                child: riderLook
                    ? AppRoleScope(look: AppRoleLook.rider, child: page)
                    : page,
              ),
            ),
          );
          await tester.pumpAndSettle();
          // The selected tab's label sits on the pill the tab bar paints
          // itself, which the check can't see (checked in the shots).
          problems.addAll(lowContrast(tester, name, skipInside: {'TabBar'}));
          await settleAway(tester);
        }
        expect(problems, isEmpty, reason: problems.join(' | '));
      });
    });
  }

  group('signed out, dark look', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies();
      await getIt<ThemeModeCubit>().choose(ThemeMode.dark);
    });

    testWidgets('the sign-in screen is readable', (tester) async {
      await tester.pumpWidget(const HettaApp());
      await tester.pumpAndSettle();
      final List<String> problems = lowContrast(tester, 'Login');
      await settleAway(tester);
      expect(problems, isEmpty, reason: problems.join(' | '));
    });
  });
}

/// Takes the app down and lets its timers (debounces, animations) finish.
Future<void> settleAway(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

/// [skipInside] names widgets whose text sits on a background the check
/// can't see (the role band painted beside a page's list, not under it).
List<String> lowContrast(
  WidgetTester tester,
  String screen, {
  Set<String> skipInside = const {},
}) {
  final List<String> problems = [];
  for (final Element element in tester.allElements) {
    final RenderObject? object = element.renderObject;
    if (element.widget is! RichText || object is! RenderParagraph) continue;
    if (skipInside.any((name) => insideOf(element, name, depth: 120))) continue;
    if (!object.hasSize || object.size.isEmpty) continue;
    final String text = object.text.toPlainText().trim();
    final TextStyle? style = object.text.style;
    // Icons are glyphs of the icon font; WCAG asks 3:1 for them (1.4.11).
    final bool icon = style?.fontFamily?.contains('MaterialIcons') ?? false;
    if (text.isEmpty ||
        (!icon && !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(text))) {
      continue;
    }
    final Color? ink = style?.color;
    if (ink == null || ink.a == 0) continue;
    // The picture placeholder's icon is decoration, not information.
    if (icon && insideOf(element, 'AppImagePlaceholder')) continue;
    final Color? paper = backgroundBehind(object);
    if (paper == null) continue;
    final double ratio = contrast(blend(ink, paper), paper);
    final double size = style?.fontSize ?? 14;
    final bool bold = (style?.fontWeight?.value ?? 400) >= 700;
    final bool large = icon || size >= 18 || (bold && size >= 14);
    if (ratio < (large ? 3.0 : 4.5)) {
      final String label = icon
          ? 'icon U+${text.runes.first.toRadixString(16)}'
          : text.length > 30
          ? '${text.substring(0, 30)}…'
          : text;
      problems.add(
        '$screen: "$label" '
        '${hex(ink)} on ${hex(paper)} = ${ratio.toStringAsFixed(2)} '
        '<- ${ownerOf(element)}',
      );
    }
  }
  return problems;
}

/// The first opaque color painted under [object], with translucent layers
/// on the way blended over it. Null when a gradient or picture is on the
/// way (no single color to compare with).
Color? backgroundBehind(RenderObject object) {
  final List<Color> layers = [];
  RenderObject? node = object.parent;
  while (node != null) {
    Color? fill;
    if (node is RenderDecoratedBox) {
      final Decoration decoration = node.decoration;
      if (decoration is BoxDecoration) {
        if (decoration.gradient != null || decoration.image != null) {
          return null;
        }
        fill = decoration.color;
      } else if (decoration is ShapeDecoration) {
        if (decoration.gradient != null || decoration.image != null) {
          return null;
        }
        fill = decoration.color;
      }
    } else if (node is RenderPhysicalModel) {
      fill = node.color;
    } else if (node is RenderPhysicalShape) {
      fill = node.color;
    } else if (node.runtimeType.toString() == '_RenderColoredBox') {
      // Container(color: …) paints through ColoredBox, a private class.
      fill = (node as dynamic).color as Color;
    } else if (node is RenderImage || node is RenderCustomPaint) {
      // A picture or painting may sit under the text.
      if (node is RenderImage) return null;
    }
    if (fill != null && fill.a > 0) {
      layers.add(fill);
      if (fill.a >= 1) break;
    }
    node = node.parent;
  }
  if (layers.isEmpty || layers.last.a < 1) return null;
  Color result = layers.removeLast();
  for (final Color layer in layers.reversed) {
    result = blend(layer, result);
  }
  return result;
}

Color blend(Color top, Color bottom) {
  final double a = top.a;
  return Color.from(
    alpha: 1,
    red: top.r * a + bottom.r * (1 - a),
    green: top.g * a + bottom.g * (1 - a),
    blue: top.b * a + bottom.b * (1 - a),
  );
}

double luminance(Color color) {
  double channel(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrast(Color a, Color b) {
  final double x = luminance(a);
  final double y = luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

String hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

/// True when a widget named [type] is among [element]'s nearest ancestors.
bool insideOf(Element element, String type, {int depth = 16}) {
  bool found = false;
  int seen = 0;
  element.visitAncestorElements((ancestor) {
    found = ancestor.widget.runtimeType.toString() == type;
    return !found && ++seen < depth;
  });
  return found;
}

String ownerOf(Element element) {
  final List<String> chain = [];
  element.visitAncestorElements((ancestor) {
    final String name = ancestor.widget.runtimeType.toString();
    if (!name.startsWith('_') &&
        RegExp(r'^[A-Z]').hasMatch(name) &&
        !const {
          'Text',
          'RichText',
          'DefaultTextStyle',
          'Padding',
          'Align',
          'Center',
          'Expanded',
          'Flexible',
          'SizedBox',
          'Row',
          'Column',
          'Semantics',
          'MergeSemantics',
          'ConstrainedBox',
          'Container',
          'DecoratedBox',
          'ClipRRect',
          'Builder',
          'Stack',
          'Positioned',
          'IconTheme',
          'AnimatedDefaultTextStyle',
          'Material',
          'InkWell',
          'Listener',
          'MouseRegion',
          'GestureDetector',
          'RawGestureDetector',
          'Opacity',
          'FadeTransition',
          'Transform',
          'Wrap',
          'Flex',
          'KeyedSubtree',
          'RepaintBoundary',
          'Ink',
          'LimitedBox',
          'FittedBox',
          'AnimatedContainer',
          'AnimatedOpacity',
          'Focus',
          'Actions',
          'Shortcuts',
          'InkResponse',
          'ButtonStyleButton',
        }.contains(name)) {
      chain.add(name);
    }
    return chain.length < 2;
  });
  return chain.join(' < ');
}
