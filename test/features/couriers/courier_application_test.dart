import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/couriers/couriers.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:hetta/features/couriers/domain/repositories/couriers_repository.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/courier_apply_screen.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_cubit.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_apply_view.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_menu.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/auth_fake.dart';
import '../../fakes/couriers_fake.dart';
import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

final class _Repo implements CouriersRepository {
  CourierApplicationDraft? sent;
  String? reviewed;

  @override
  Future<Either<Failure, Unit>> submit(CourierApplicationDraft draft) async {
    sent = draft;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> review(
    String applicationId, {
    required bool approve,
    String reason = '',
  }) async {
    reviewed = '$applicationId:$approve:$reason';
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const Map<CourierPaper, String> _allPapers = {
  CourierPaper.idFront: 'u/1.jpg',
  CourierPaper.idBack: 'u/2.jpg',
  CourierPaper.drivingLicense: 'u/3.jpg',
  CourierPaper.vehicleLicense: 'u/4.jpg',
};

CourierFormProblem? _problem({
  CourierVehicle? vehicle = CourierVehicle.walking,
  String name = 'Ali Hassan',
  String phone = '010 1234-5678',
  String address = 'Fouad St',
  String city = 'Alexandria',
  int? age = 22,
  Map<CourierPaper, String> papers = _allPapers,
}) => SubmitCourierApplicationUseCase.problemOf(
  vehicle: vehicle,
  fullName: name,
  phone: phone,
  address: address,
  city: city,
  age: age,
  papers: papers,
);

void main() {
  group('an application is sent only when complete', () {
    const Map<CourierPaper, String> idOnly = {
      CourierPaper.idFront: 'u/1.jpg',
      CourierPaper.idBack: 'u/2.jpg',
    };
    for (final (String why, CourierFormProblem? Function() check, Object? want)
        in [
          ('all there', _problem, null),
          (
            'no vehicle',
            () => _problem(vehicle: null),
            CourierFormProblem.vehicle,
          ),
          (
            'a one-letter name',
            () => _problem(name: ' A '),
            CourierFormProblem.name,
          ),
          (
            'a short phone',
            () => _problem(phone: '0101'),
            CourierFormProblem.phone,
          ),
          (
            'letters in the phone',
            () => _problem(phone: '01O12345678'),
            CourierFormProblem.phone,
          ),
          (
            'no address',
            () => _problem(address: ' '),
            CourierFormProblem.address,
          ),
          ('no city', () => _problem(city: ''), CourierFormProblem.city),
          ('17 years old', () => _problem(age: 17), CourierFormProblem.age),
          ('no age', () => _problem(age: null), CourierFormProblem.age),
          ('on foot with the ID only', () => _problem(papers: idOnly), null),
          (
            'a motorcycle without licenses',
            () => _problem(vehicle: CourierVehicle.motorcycle, papers: idOnly),
            CourierFormProblem.papers,
          ),
          (
            'no ID back',
            () => _problem(papers: {CourierPaper.idFront: 'u/1.jpg'}),
            CourierFormProblem.papers,
          ),
        ]) {
      test(why, () => expect(check(), want));
    }
  });

  test('a sent application is trimmed and carries only its papers', () async {
    final _Repo repo = _Repo();
    final result = await SubmitCourierApplicationUseCase(repo)(
      vehicle: CourierVehicle.bicycle,
      fullName: '  Ali Hassan ',
      phone: '010 1234-5678',
      address: ' Fouad St ',
      city: ' Alexandria',
      age: 22,
      isStudent: true,
      papers: _allPapers,
    );
    expect(result.isRight(), isTrue);
    expect(
      repo.sent,
      const CourierApplicationDraft(
        vehicle: CourierVehicle.bicycle,
        fullName: 'Ali Hassan',
        phone: '01012345678',
        address: 'Fouad St',
        city: 'Alexandria',
        age: 22,
        isStudent: true,
        papers: {
          CourierPaper.idFront: 'u/1.jpg',
          CourierPaper.idBack: 'u/2.jpg',
        },
      ),
    );
  });

  test('a rejection needs a reason; an approval does not', () async {
    final _Repo repo = _Repo();
    final ReviewCourierApplicationUseCase review =
        ReviewCourierApplicationUseCase(repo);
    final refused = await review('7', approve: false, reason: ' x ');
    expect(refused.getLeft().toNullable(), isA<ValidationFailure>());
    expect(repo.reviewed, isNull);
    await review('7', approve: true, reason: 'ignored');
    expect(repo.reviewed, '7:true:');
    await review('7', approve: false, reason: ' Blurry ID ');
    expect(repo.reviewed, '7:false:Blurry ID');
  });

  testWidgets('only customers are offered to become partners', (tester) async {
    for (final (UserRole role, bool offered) in [
      (UserRole.customer, true),
      (UserRole.rider, false),
      (UserRole.admin, false),
    ]) {
      await pumpLocalized(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: ProfileMenu(role: role, onLogOut: () {}),
          ),
        ),
      );
      expect(
        find.text('Register as a partner'),
        offered ? findsOneWidget : findsNothing,
        reason: role.name,
      );
      expect(find.text('Notifications'), findsNothing);
    }
  });

  group('with the app', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    Future<void> settle(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await settle(tester);
    }

    testWidgets('a customer applies, waits, and becomes a rider', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final CouriersMockDataSource source =
          getIt<CouriersRemoteDataSource>() as CouriersMockDataSource;

      await tester.pumpWidget(const HettaApp());
      await settle(tester);
      await tester.tap(find.text('Profile').last);
      await settle(tester);
      await tapText(tester, 'Register as a partner');

      // What the work is, then the form, filled in from the profile.
      expect(find.text('Earn by delivering with Hetta'), findsOneWidget);
      await tester.tap(find.text('Start my application'));
      await settle(tester);
      expect(find.text('Yahya Ramadan'), findsOneWidget);
      expect(find.text('01012345678'), findsOneWidget);

      // A motorcycle asks for the licenses too.
      expect(find.text('Driving license'), findsNothing);
      await tester.tap(find.text('Motorcycle'));
      await tester.pumpAndSettle();
      expect(find.text('Driving license'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Street and area'),
        'Fouad St',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Alexandria'),
        'Alexandria',
      );
      await tester.enterText(
        find.widgetWithText(TextField, '18 or older'),
        '٢٢',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      // Without the papers it is not sent.
      await tester.tap(find.text('Send my application'));
      await settle(tester);
      expect(find.text('Add the photos of your papers.'), findsOneWidget);
      expect(source.all, isEmpty);

      // The photos (picked from the camera in the app).
      final CourierApplyCubit cubit = tester
          .element(find.byType(CourierApplyView))
          .read<CourierApplyCubit>();
      for (final CourierPaper paper in CourierPaper.values) {
        await cubit.addPaper(paper, Uint8List(4), extension: 'jpg');
      }
      await tester.pumpAndSettle();
      expect(find.text('Photo added, tap to change it'), findsNWidgets(4));

      await tester.tap(find.text('Send my application'));
      await settle(tester);
      final CourierApplication sent = source.all.single;
      expect(sent.vehicle, CourierVehicle.motorcycle);
      expect(sent.age, 22);
      expect(sent.papers.length, 4);
      expect(find.text('Your application is under review'), findsOneWidget);

      // The main admin approves; the account is read again.
      await source.review(sent.id, true, '');
      (getIt<AuthRepository>() as FakeAuthRepository).roleOnServer = 'rider';
      // Pulled to refresh (the profile fake answers after a delay).
      cubit.start();
      await settle(tester);
      expect(find.text("You're a Hetta rider!"), findsOneWidget);
      expect(getIt<AuthSession>().role, 'customer');
      await tester.tap(find.text('Start delivering'));
      await settle(tester);
      expect(getIt<AuthSession>().role, 'rider');
      expect(find.byType(CourierApplyView), findsNothing);
      expect(find.text('Rider dashboard'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('after a rejection the reason shows and they apply again', (
      tester,
    ) async {
      final CouriersMockDataSource source =
          getIt<CouriersRemoteDataSource>() as CouriersMockDataSource;
      await source.submit(
        const CourierApplicationDraft(
          vehicle: CourierVehicle.bicycle,
          fullName: 'Ali Hassan',
          phone: '01012345678',
          address: 'Fouad St',
          city: 'Alexandria',
          age: 22,
          isStudent: false,
          papers: {
            CourierPaper.idFront: 'u/1.jpg',
            CourierPaper.idBack: 'u/2.jpg',
          },
        ),
      );
      await source.review('1', false, 'Blurry ID photo');

      await pumpLocalized(tester, const CourierApplyScreen());
      expect(find.text('Your last application was not approved'), findsOne);
      expect(find.text('Reason: Blurry ID photo'), findsOneWidget);
      await tester.tap(find.text('Apply again'));
      await tester.pumpAndSettle();
      // The last answers come back.
      expect(find.text('Ali Hassan'), findsOneWidget);
      expect(find.text('Fouad St'), findsOneWidget);
    });

    testWidgets('the main admin reads the papers and rejects with a reason', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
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
          papers: _allPapers,
        ),
      );
      source.brokenLinks.add('u/4.jpg');

      await pumpLocalized(tester, const Scaffold(body: AdminCouriersTab()));
      expect(find.text('Omar Said'), findsOneWidget);
      expect(find.text('Car · Alexandria · 30 years old · Student'), findsOne);

      await tester.tap(find.text('Omar Said'));
      await tester.pumpAndSettle();
      expect(find.text('ID card, front'), findsOneWidget);
      expect(find.text('Vehicle license'), findsOneWidget);
      expect(find.text("Couldn't open the picture"), findsOneWidget);
      expect(find.text('test@hetta.com'), findsOneWidget);

      await tester.ensureVisible(find.text('Reject'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'No vehicle license');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Reject'));
      await tester.pumpAndSettle();

      expect(source.all.single.status, CourierApplicationStatus.rejected);
      expect(source.all.single.rejectReason, 'No vehicle license');
      expect(find.text('No applications waiting for you.'), findsOneWidget);
      await tester.tap(find.text('Decided'));
      await tester.pumpAndSettle();
      expect(find.text('Rejected'), findsOneWidget);
    });
  });
}
