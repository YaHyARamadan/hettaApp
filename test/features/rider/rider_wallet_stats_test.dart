import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/data/models/rider_wallet_stats_model.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/cubit/rider_wallet_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/rider_wallet_screen.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_earnings_bar.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

/// Answers the month late: it comes back after the quarter was picked.
final class _SlowMonth implements RiderRepository {
  final Completer<void> month = Completer<void>();

  @override
  Future<Either<Failure, RiderWalletStats>> getWalletStats(
    StatsPeriod period,
  ) async {
    if (period == StatsPeriod.month) await month.future;
    return Right(RiderWalletStats(period: period, orders: period.days));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Answers with an empty period and remembers which periods were asked.
final class _Stats implements RiderRepository {
  final List<StatsPeriod> asked = [];

  @override
  Future<Either<Failure, RiderWalletStats>> getWalletStats(
    StatsPeriod period,
  ) async {
    asked.add(period);
    return Right(RiderWalletStats(period: period, orders: 2));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<EarningsBar> _days(int count, int Function(int i) earned) => [
  for (int i = 0; i < count; i++)
    EarningsBar(
      start: DateTime(2026, 9, 10).add(Duration(days: i)),
      earningsInPiasters: earned(i),
      orders: earned(i) ~/ 1000,
    ),
];

void main() {
  group('the period numbers', () {
    test('90 days are read as weeks ending today', () {
      final RiderWalletStats stats = RiderWalletStats(
        period: StatsPeriod.quarter,
        days: _days(90, (_) => 1000),
      );
      final List<EarningsBar> bars = stats.bars;
      expect(bars, hasLength(13));
      // The last week is the last 7 days; the first holds what is left.
      expect(bars.last.start, stats.days[83].start);
      expect(bars.last.earningsInPiasters, 7000);
      expect(bars.first.earningsInPiasters, 6000);
      expect(
        bars.fold<int>(0, (sum, bar) => sum + bar.earningsInPiasters),
        90000,
      );
    });

    test('7 and 30 days stay by day', () {
      final RiderWalletStats stats = RiderWalletStats(
        period: StatsPeriod.month,
        days: _days(30, (i) => i * 100),
      );
      expect(stats.bars, hasLength(30));
      expect(stats.bestDay, stats.days.last);
    });

    test('compares with the period before', () {
      const RiderWalletStats up = RiderWalletStats(
        period: StatsPeriod.week,
        earningsInPiasters: 11500,
        previousEarningsInPiasters: 10000,
        orders: 4,
      );
      expect(up.earningsChangePercent, 15);
      expect(up.averagePerOrderInPiasters, 2875);
      const RiderWalletStats first = RiderWalletStats(
        period: StatsPeriod.week,
        earningsInPiasters: 500,
      );
      expect(first.earningsChangePercent, isNull);
      expect(
        const RiderWalletStats(
          period: StatsPeriod.week,
          earningsInPiasters: 5000,
          previousEarningsInPiasters: 10000,
        ).earningsChangePercent,
        -50,
      );
    });

    test('a period without lines is quiet; a withdrawal is not', () {
      expect(const RiderWalletStats(period: StatsPeriod.week).isQuiet, isTrue);
      expect(
        const RiderWalletStats(
          period: StatsPeriod.week,
          withdrawnInPiasters: 100,
        ).isQuiet,
        isFalse,
      );
      expect(const RiderWalletStats(period: StatsPeriod.week).bestDay, isNull);
    });
  });

  test('reads the server answer (migration 0042)', () {
    final RiderWalletStats stats = RiderWalletStatsModel.fromJson({
      'days': 7,
      'orders': 4,
      'series': [
        {'day': '2026-12-02', 'orders': 0, 'earnings': 0},
        {'day': '2026-12-04', 'orders': 1, 'earnings': 2000},
        {'day': 'not a day', 'orders': 1, 'earnings': 9},
      ],
      'earnings': 6772,
      'collected': '54050',
      'commission': 0,
      'wallet_in': 400,
      'wallet_out': 1000,
      'lifetime_orders': 4,
      'lifetime_earnings': 6772,
      'previous_earnings': 0,
    }, StatsPeriod.week);
    expect(stats.earningsInPiasters, 6772);
    expect(stats.collectedInPiasters, 54050);
    expect(stats.walletNetInPiasters, -600);
    expect(stats.days, hasLength(2));
    expect(stats.days[1].start, DateTime(2026, 12, 4));
    expect(stats.days[1].earningsInPiasters, 2000);
    expect(
      RiderWalletStatsModel.fromJson(null, StatsPeriod.month),
      const RiderWalletStats(period: StatsPeriod.month),
    );
  });

  test('picking a period reads it once, with a skeleton meanwhile', () async {
    final _Stats repo = _Stats();
    final RiderWalletStatsCubit cubit = RiderWalletStatsCubit(
      GetRiderWalletStatsUseCase(repo),
    );
    await cubit.load();
    final List<LoadState<RiderWalletStats>> seen = [];
    final sub = cubit.stream.listen(seen.add);
    await cubit.choose(StatsPeriod.quarter);
    await cubit.choose(StatsPeriod.quarter);
    await sub.cancel();
    expect(repo.asked, [StatsPeriod.week, StatsPeriod.quarter]);
    expect(cubit.period, StatsPeriod.quarter);
    expect(seen.first, isA<Loading<RiderWalletStats>>());
    expect(
      (cubit.state as Loaded<RiderWalletStats>).data.period,
      StatsPeriod.quarter,
    );
    await cubit.close();
  });

  test('a late answer for an old period never shows', () async {
    final _SlowMonth repo = _SlowMonth();
    final RiderWalletStatsCubit cubit = RiderWalletStatsCubit(
      GetRiderWalletStatsUseCase(repo),
    );
    await cubit.load();
    final Future<void> month = cubit.choose(StatsPeriod.month);
    await cubit.choose(StatsPeriod.quarter);
    repo.month.complete();
    await month;
    expect(cubit.period, StatsPeriod.quarter);
    expect(
      (cubit.state as Loaded<RiderWalletStats>).data.period,
      StatsPeriod.quarter,
    );
    await cubit.close();
  });

  group('the wallet page', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    testWidgets('shows the dashboard by day, then by week for 90 days', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpLocalized(tester, const RiderWalletScreen());

      expect(find.text('Your money, analysed'), findsOneWidget);
      expect(find.text('Earnings by day'), findsOneWidget);
      expect(find.text('Money flow'), findsOneWidget);
      expect(find.text('Latest transactions'), findsOneWidget);
      expect(find.byType(RiderEarningsBar), findsNWidgets(7));
      expect(find.text('Tap a bar to see its details'), findsOneWidget);

      await tester.tap(find.byType(RiderEarningsBar).last);
      await tester.pumpAndSettle();
      expect(find.text('Tap a bar to see its details'), findsNothing);

      await tester.tap(find.text('90 days'));
      await tester.pumpAndSettle();
      expect(find.text('Earnings by week'), findsOneWidget);
      expect(find.byType(RiderEarningsBar), findsNWidgets(13));
    });
  });
}
