import 'package:equatable/equatable.dart';

/// How far back the wallet dashboard looks.
enum StatsPeriod {
  week(7),
  month(30),
  quarter(90);

  const StatsPeriod(this.days);

  /// The days counted, today included.
  final int days;
}

/// One bar of the earnings chart: a day, or a week for [StatsPeriod.quarter].
final class EarningsBar extends Equatable {
  const EarningsBar({
    required this.start,
    this.earningsInPiasters = 0,
    this.orders = 0,
  });

  /// The first day the bar counts (a Cairo calendar day).
  final DateTime start;
  final int earningsInPiasters;
  final int orders;

  @override
  List<Object?> get props => [start, earningsInPiasters, orders];
}

/// The rider's money over a [period] (migration 0042), by Cairo days.
final class RiderWalletStats extends Equatable {
  const RiderWalletStats({
    required this.period,
    this.earningsInPiasters = 0,
    this.orders = 0,
    this.commissionInPiasters = 0,
    this.collectedInPiasters = 0,
    this.transfersInPiasters = 0,
    this.withdrawnInPiasters = 0,
    this.penaltiesInPiasters = 0,
    this.settledInPiasters = 0,
    this.walletInInPiasters = 0,
    this.walletOutInPiasters = 0,
    this.previousEarningsInPiasters = 0,
    this.previousOrders = 0,
    this.lifetimeEarningsInPiasters = 0,
    this.lifetimeOrders = 0,
    this.days = const [],
  });

  final StatsPeriod period;

  /// What the rider earned on delivered orders.
  final int earningsInPiasters;
  final int orders;

  /// The company's part of the delivery money the rider kept on cash
  /// orders, taken out of the wallet.
  final int commissionInPiasters;

  /// Cash (and card) taken from customers.
  final int collectedInPiasters;

  /// InstaPay and Vodafone Cash transfers, disputed ones left out.
  final int transfersInPiasters;
  final int withdrawnInPiasters;
  final int penaltiesInPiasters;

  /// What the rider handed in to the company.
  final int settledInPiasters;

  /// Everything that went into and out of the wallet.
  final int walletInInPiasters;
  final int walletOutInPiasters;

  /// The same period just before, to compare.
  final int previousEarningsInPiasters;
  final int previousOrders;
  final int lifetimeEarningsInPiasters;
  final int lifetimeOrders;

  /// One entry per day, oldest first, days without orders included.
  final List<EarningsBar> days;

  /// What one order earned on average.
  int get averagePerOrderInPiasters =>
      orders == 0 ? 0 : (earningsInPiasters / orders).round();

  /// How the earnings moved against the period before, in percent; null
  /// when there is nothing to compare with.
  int? get earningsChangePercent => previousEarningsInPiasters == 0
      ? null
      : ((earningsInPiasters - previousEarningsInPiasters) *
                100 /
                previousEarningsInPiasters)
            .round();

  /// What the period did to the wallet, plus or minus.
  int get walletNetInPiasters => walletInInPiasters - walletOutInPiasters;

  /// Money that passed through the rider's hands from customers.
  int get handledInPiasters => collectedInPiasters + transfersInPiasters;

  /// Nothing happened in the period.
  bool get isQuiet =>
      orders == 0 &&
      handledInPiasters == 0 &&
      withdrawnInPiasters == 0 &&
      penaltiesInPiasters == 0 &&
      settledInPiasters == 0;

  /// The chart's bars: one per day, or one per week (ending today) when
  /// the period is longer than a month, so the bars stay readable.
  List<EarningsBar> get bars {
    if (period.days <= 31) return days;
    final List<EarningsBar> weeks = [];
    for (int end = days.length; end > 0; end -= 7) {
      final List<EarningsBar> week = days.sublist(
        end - 7 < 0 ? 0 : end - 7,
        end,
      );
      weeks.insert(
        0,
        EarningsBar(
          start: week.first.start,
          earningsInPiasters: week.fold(
            0,
            (sum, d) => sum + d.earningsInPiasters,
          ),
          orders: week.fold(0, (sum, d) => sum + d.orders),
        ),
      );
    }
    return weeks;
  }

  /// The day that earned the most, or null when none earned anything.
  EarningsBar? get bestDay {
    EarningsBar? best;
    for (final EarningsBar day in days) {
      if (day.earningsInPiasters > (best?.earningsInPiasters ?? 0)) best = day;
    }
    return best;
  }

  factory RiderWalletStats.fromJson(Object? json, StatsPeriod period) {
    int parseInt(Object? value) => int.tryParse('${value ?? 0}') ?? 0;
    if (json is! Map) return RiderWalletStats(period: period);
    final Object? series = json['series'];
    return RiderWalletStats(
      period: period,
      earningsInPiasters: parseInt(json['earnings']),
      orders: parseInt(json['orders']),
      commissionInPiasters: parseInt(json['commission']),
      collectedInPiasters: parseInt(json['collected']),
      transfersInPiasters: parseInt(json['transfers']),
      withdrawnInPiasters: parseInt(json['withdrawn']),
      penaltiesInPiasters: parseInt(json['penalties']),
      settledInPiasters: parseInt(json['settled']),
      walletInInPiasters: parseInt(json['wallet_in']),
      walletOutInPiasters: parseInt(json['wallet_out']),
      previousEarningsInPiasters: parseInt(json['previous_earnings']),
      previousOrders: parseInt(json['previous_orders']),
      lifetimeEarningsInPiasters: parseInt(json['lifetime_earnings']),
      lifetimeOrders: parseInt(json['lifetime_orders']),
      days: [
        if (series is List)
          for (final Object? day in series)
            if (day is Map && DateTime.tryParse('${day['day']}') != null)
              EarningsBar(
                start: DateTime.parse('${day['day']}'),
                earningsInPiasters: parseInt(day['earnings']),
                orders: parseInt(day['orders']),
              ),
      ],
    );
  }

  @override
  List<Object?> get props => [
    period,
    earningsInPiasters,
    orders,
    commissionInPiasters,
    collectedInPiasters,
    transfersInPiasters,
    withdrawnInPiasters,
    penaltiesInPiasters,
    settledInPiasters,
    walletInInPiasters,
    walletOutInPiasters,
    previousEarningsInPiasters,
    previousOrders,
    lifetimeEarningsInPiasters,
    lifetimeOrders,
    days,
  ];
}
