import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestException, SupabaseClient;

abstract interface class AdminFinanceDataSource {
  Future<List<FinanceEntry>> entries({required bool flaggedOnly});
  Future<void> settle(String riderId, int amount, String note);
  Future<DeliveryPricing> pricing();
  Future<void> savePricing(DeliveryPricing pricing);
  Future<WalletSettings> walletSettings();
  Future<void> saveWalletSettings(WalletSettings settings);
  Future<List<RiderDeliveryStats>> stats(DateTime from, DateTime to);
  Future<List<WithdrawalRequest>> withdrawals({required bool pendingOnly});
  Future<void> decideWithdrawal(String id, bool approve, String note);
}

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

/// admin_ledger and admin_record_settlement (migration 0021).
final class AdminFinanceSupabaseDataSource implements AdminFinanceDataSource {
  const AdminFinanceSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<FinanceEntry>> entries({required bool flaggedOnly}) =>
      supabaseGuard(() async {
        final List<dynamic> rows;
        try {
          rows = await _client.rpc<List<dynamic>>(
            'admin_ledger',
            params: {'flagged_only': flaggedOnly},
          );
        } on PostgrestException catch (error) {
          // PGRST202: no money review on this database yet.
          if (error.code != 'PGRST202') rethrow;
          return const [];
        }
        return [
          for (final Object? item in rows)
            if (item is Map)
              FinanceEntry(
                id: '${item['id']}',
                createdAt:
                    DateTime.tryParse('${item['created_at']}')?.toLocal() ??
                    DateTime.fromMillisecondsSinceEpoch(0),
                riderId: '${item['rider_id'] ?? ''}',
                riderName: '${item['rider_name'] ?? ''}',
                kind: '${item['kind'] ?? ''}',
                method: '${item['method'] ?? 'cash'}',
                amountInPiasters: _int(item['amount_piasters']),
                orderId: item['order_id'] == null
                    ? null
                    : '${item['order_id']}',
                customerName: '${item['customer_name'] ?? ''}',
                reference: '${item['reference'] ?? ''}',
                status: PaymentRecordStatus.parse(item['status']),
                orderTotalInPiasters: item['order_total_piasters'] == null
                    ? null
                    : _int(item['order_total_piasters']),
                flagged: item['flagged'] == true,
              ),
        ];
      });

  @override
  Future<void> settle(String riderId, int amount, String note) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_record_settlement',
      params: {'rider': riderId, 'amount_piasters': amount, 'note': note},
    ),
  );

  /// The pricing columns of app_settings (migrations 0023 and 0025). On a
  /// database without 0025 the split columns are missing (42703), so only
  /// the 0023 ones are read.
  @override
  Future<DeliveryPricing> pricing() => supabaseGuard(() async {
    const String base =
        'base_delivery_fee_piasters, per_km_piasters, '
        'min_delivery_fee_piasters, max_delivery_fee_piasters';
    Map<String, dynamic> row;
    try {
      row = await _client
          .from('app_settings')
          .select(
            '$base, road_factor, delivery_adjust_percent, '
            'rider_share_percent, app_fee_percent',
          )
          .limit(1)
          .single();
    } on PostgrestException catch (error) {
      if (error.code != '42703') rethrow;
      row = await _client.from('app_settings').select(base).limit(1).single();
    }
    return DeliveryPricing(
      baseInPiasters: _int(row['base_delivery_fee_piasters']),
      perKmInPiasters: _int(row['per_km_piasters']),
      minInPiasters: _int(row['min_delivery_fee_piasters']),
      maxInPiasters: _int(row['max_delivery_fee_piasters']),
      roadFactor: (row['road_factor'] as num?)?.toDouble() ?? 1.3,
      adjustPercent: (row['delivery_adjust_percent'] as num?)?.toInt() ?? 0,
      riderSharePercent: (row['rider_share_percent'] as num?)?.toInt() ?? 100,
      appFeePercent: (row['app_fee_percent'] as num?)?.toDouble() ?? 0,
    );
  });

  @override
  Future<void> savePricing(DeliveryPricing pricing) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_update_pricing_v2',
      params: {
        'base_piasters': pricing.baseInPiasters,
        'per_km': pricing.perKmInPiasters,
        'min_fee': pricing.minInPiasters,
        'max_fee': pricing.maxInPiasters,
        'road_factor': pricing.roadFactor,
        'adjust_percent': pricing.adjustPercent,
        'rider_share': pricing.riderSharePercent,
        'app_fee': pricing.appFeePercent,
      },
    ),
  );

  /// The wallet rules (migration 0031).
  @override
  Future<WalletSettings> walletSettings() => supabaseGuard(() async {
    final Map<String, dynamic> row = await _client
        .from('app_settings')
        .select('rider_min_balance_piasters, withdrawal_days')
        .limit(1)
        .single();
    return WalletSettings(
      minBalanceInPiasters: _int(row['rider_min_balance_piasters']),
      withdrawalDays: _int(row['withdrawal_days']),
    );
  });

  @override
  Future<void> saveWalletSettings(WalletSettings settings) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_update_wallet_settings',
      params: {
        'min_balance_piasters': settings.minBalanceInPiasters,
        'withdrawal_days': settings.withdrawalDays,
      },
    ),
  );

  /// admin_delivery_stats (migration 0025).
  @override
  Future<List<RiderDeliveryStats>> stats(DateTime from, DateTime to) =>
      supabaseGuard(() async {
        final List<dynamic> rows = await _client.rpc<List<dynamic>>(
          'admin_delivery_stats',
          params: {
            'from_at': from.toUtc().toIso8601String(),
            'to_at': to.toUtc().toIso8601String(),
          },
        );
        return [
          for (final Object? raw in rows)
            if (raw is Map)
              RiderDeliveryStats(
                riderId: raw['rider_id'] as String?,
                riderName: '${raw['rider_name'] ?? ''}',
                orders: _int(raw['orders']),
                items: _int(raw['items']),
                km: double.tryParse('${raw['km'] ?? 0}') ?? 0,
                goodsInPiasters: _int(raw['goods_piasters']),
                deliveryInPiasters: _int(raw['delivery_piasters']),
                discountInPiasters: _int(raw['discount_piasters']),
                riderEarningsInPiasters: _int(raw['rider_earnings_piasters']),
                appFeesInPiasters: _int(raw['app_fees_piasters']),
                companyMarginInPiasters: _int(raw['company_margin_piasters']),
              ),
        ];
      });

  /// admin_withdrawals and admin_decide_withdrawal (migration 0033).
  @override
  Future<List<WithdrawalRequest>> withdrawals({required bool pendingOnly}) =>
      supabaseGuard(() async {
        final List<dynamic> rows;
        try {
          rows = await _client.rpc<List<dynamic>>(
            'admin_withdrawals',
            params: {'pending_only': pendingOnly},
          );
        } on PostgrestException catch (error) {
          // PGRST202: no wallet withdrawals on this database yet.
          if (error.code != 'PGRST202') rethrow;
          return const [];
        }
        return [
          for (final Object? item in rows)
            if (item is Map)
              WithdrawalRequest(
                id: '${item['id']}',
                riderId: '${item['rider_id'] ?? ''}',
                riderName: '${item['rider_name'] ?? ''}',
                riderPhone: '${item['rider_phone'] ?? ''}',
                amountInPiasters: _int(item['amount_piasters']),
                status: WithdrawalStatus.parse(item['status']),
                note: '${item['note'] ?? ''}',
                createdAt:
                    DateTime.tryParse('${item['created_at']}')?.toLocal() ??
                    DateTime.fromMillisecondsSinceEpoch(0),
                decidedAt: DateTime.tryParse('${item['decided_at'] ?? ''}')
                    ?.toLocal(),
                balanceInPiasters: _int(item['balance']),
              ),
        ];
      });

  @override
  Future<void> decideWithdrawal(String id, bool approve, String note) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'admin_decide_withdrawal',
          params: {
            'request_id': int.parse(id),
            'approve': approve,
            'note': note,
          },
        ),
      );
}
