import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';

/// Reads rider_wallet_stats (migration 0042) into [RiderWalletStats].
abstract final class RiderWalletStatsModel {
  static int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

  static RiderWalletStats fromJson(Object? json, StatsPeriod period) {
    if (json is! Map) return RiderWalletStats(period: period);
    final Object? series = json['series'];
    return RiderWalletStats(
      period: period,
      earningsInPiasters: _int(json['earnings']),
      orders: _int(json['orders']),
      commissionInPiasters: _int(json['commission']),
      collectedInPiasters: _int(json['collected']),
      transfersInPiasters: _int(json['transfers']),
      withdrawnInPiasters: _int(json['withdrawn']),
      penaltiesInPiasters: _int(json['penalties']),
      settledInPiasters: _int(json['settled']),
      walletInInPiasters: _int(json['wallet_in']),
      walletOutInPiasters: _int(json['wallet_out']),
      previousEarningsInPiasters: _int(json['previous_earnings']),
      previousOrders: _int(json['previous_orders']),
      lifetimeEarningsInPiasters: _int(json['lifetime_earnings']),
      lifetimeOrders: _int(json['lifetime_orders']),
      days: [
        if (series is List)
          for (final Object? day in series)
            if (day is Map && DateTime.tryParse('${day['day']}') != null)
              EarningsBar(
                start: DateTime.parse('${day['day']}'),
                earningsInPiasters: _int(day['earnings']),
                orders: _int(day['orders']),
              ),
      ],
    );
  }
}
