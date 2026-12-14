import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/place_editor_sheet.dart';
import 'package:hetta/features/places/data/datasources/places_remote_datasource.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_kind_pill.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

const PartnerPlace _valid = PartnerPlace(
  nameEn: 'Grill',
  nameAr: 'جريل',
  point: GeoPoint(31.2, 29.9),
);

void main() {
  group('a place is saved only with a page in range', () {
    for (final (String why, PartnerPlace place, bool ok) in [
      ('the basics', _valid, true),
      ('no map point', _valid.copyWith(point: const GeoPoint(0, 0)), false),
      ('rating 5', _valid.copyWith(rating: () => 5), true),
      ('rating above 5', _valid.copyWith(rating: () => 5.1), false),
      ('a discount of 0', _valid.copyWith(discountPercent: () => 0), false),
      ('a discount of 90', _valid.copyWith(discountPercent: () => 90), true),
      (
        'a negative bill',
        _valid.copyWith(priceForTwoPiasters: () => -1),
        false,
      ),
      (
        'hours 09:30',
        _valid.copyWith(opensAt: '09:30', closesAt: '23:00'),
        true,
      ),
      ('hour 25:00', _valid.copyWith(opensAt: '25:00'), false),
      (
        'too many photos',
        _valid.copyWith(galleryImages: List.filled(31, 'x')),
        false,
      ),
    ]) {
      test(why, () => expect(SavePlaceUseCase.isValid(place), ok));
    }
  });

  test('a shop is a market order, a restaurant a meal', () {
    expect(RequestKind.forPlaceCategory('groceries'), RequestKind.market);
    expect(RequestKind.forPlaceCategory(' Fruits '), RequestKind.market);
    expect(RequestKind.forPlaceCategory('pizza'), RequestKind.restaurant);
    expect(RequestKind.forPlaceCategory(''), RequestKind.restaurant);
  });

  test("the customer's point: the default pin, else the newest", () {
    Address at(String id, {bool home = false, GeoPoint? point}) => Address(
      id: id,
      type: AddressType.other,
      label: id,
      street: '',
      city: '',
      isDefault: home,
      point: point,
    );
    const GeoPoint a = GeoPoint(1, 1);
    const GeoPoint b = GeoPoint(2, 2);
    expect(Address.customerPoint([at('d', home: true, point: a)]), a);
    expect(
      Address.customerPoint([
        at('d', home: true),
        at('old', point: a),
        at('new', point: b),
      ]),
      b,
    );
    expect(Address.customerPoint([at('d', home: true)]), isNull);
  });

  group('with the app', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'onboarding_seen': true,
        'order_anything_intro_seen': true,
      });
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    testWidgets('a restaurant page leads to a written order from it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const HettaApp());
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();
      final Finder grill = find.text('Hetta Grill');
      await tester.scrollUntilVisible(
        grill,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(grill);
      await tester.pumpAndSettle();

      expect(find.text('Hetta Grill'), findsOneWidget);
      expect(find.text('Grills and sandwiches, cooked on charcoal.'), findsOne);
      expect(find.text('4.6'), findsOneWidget);
      expect(find.text('EGP 350 for two'), findsOneWidget);
      expect(find.text('15% OFF'), findsOneWidget);
      expect(find.text('Open now · Hours 12:00 – 23:30'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      // The menu, photos and amenities sit behind tabs, the menu first.
      await tester.scrollUntilVisible(
        find.text('Amenities'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Photos'), findsOneWidget);
      await tester.tap(find.text('Amenities'));
      await tester.pumpAndSettle();
      expect(find.text('Family section'), findsOneWidget);
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      // A menu page opens full screen.
      await tester.tap(find.bySemanticsLabel('Menu 1'));
      await tester.pumpAndSettle();
      expect(find.text('Picture 1 of 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Write your order'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Write your order'));
      await tester.pumpAndSettle();
      // The order is from this restaurant, as a meal.
      expect(find.text('Hetta Grill'), findsOneWidget);
      final RequestKindPill kind = tester.widget(
        find.ancestor(
          of: find.text('Restaurant'),
          matching: find.byType(RequestKindPill),
        ),
      );
      expect(kind.selected, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('editing one field keeps everything else', (tester) async {
      final PlacesRemoteDataSource source = getIt<PlacesRemoteDataSource>();
      final PartnerPlace grill = (await source.list(id: 'place-grill')).single;
      final PlacesCubit cubit = getIt<PlacesCubit>();
      await pumpLocalized(
        tester,
        BlocProvider.value(
          value: cubit,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => PlaceEditorSheet.show(
                  context,
                  place: grill,
                  upload: (_, _) async => const Right('assets/x.png'),
                ),
                child: const Text('edit'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && w.controller?.text == 'Hetta Grill',
        ),
        'Hetta Grill House',
      );
      // Done typing, then scroll Save into view (the form's text fields
      // take vertical drags).
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final PartnerPlace saved = (await source.list(id: 'place-grill')).single;
      expect(saved, grill.copyWith(nameEn: 'Hetta Grill House'));
      expect(find.byType(PlaceEditorSheet), findsNothing);
      expect(find.text('Saved'), findsOneWidget);
      await cubit.close();
    });
  });
}
