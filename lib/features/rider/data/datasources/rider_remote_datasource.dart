import 'dart:typed_data';

import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/rider/data/models/rider_wallet_stats_model.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException, SupabaseClient;

abstract interface class RiderRemoteDataSource {
  Future<List<StaffOrder>> getOrders();
  Future<void> claim(String orderId, int extraFeeInPiasters);
  Future<void> reject(String orderId);
  Future<void> markStep(String orderId, RiderStep step, {Uint8List? photo});
  Future<void> shareLocation(double latitude, double longitude);
  Future<RiderStats> getStats();
  Future<bool> isOnline();
  Future<bool> setOnline(bool online);
  Future<void> offerPrice(String orderId, int extraInPiasters);
  Future<void> withdrawPrice(String orderId);
  Future<void> rateCustomer(String orderId, int stars);

  /// Records what a private order cost at the shop, with [receipt]'s photo.
  Future<void> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  );
  Future<List<RiderRating>> getRatings();
  Future<RiderWallet> getWallet();
  Future<List<LedgerEntry>> getLedger();
  Future<RiderWalletStats> getWalletStats(StatsPeriod period);
  Future<void> requestWithdrawal(int amountInPiasters);
  Future<void> cancelWithdrawal();
}

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

final class RiderSupabaseDataSource implements RiderRemoteDataSource {
  const RiderSupabaseDataSource(this._client);

  final SupabaseClient _client;

  static int _id(String orderId) => int.tryParse(orderId) ?? -1;

  @override
  Future<List<StaffOrder>> getOrders() => supabaseGuard(() async {
    final String? me = _client.auth.currentUser?.id;
    final List<dynamic> rows = await _client.rpc<List<dynamic>>('staff_orders');
    return [
      for (final row in rows)
        StaffOrderModel.fromJson(
          Map<String, dynamic>.from(row as Map),
          myId: me,
        ),
    ];
  });

  @override
  Future<void> claim(String orderId, int extraFeeInPiasters) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_claim_order',
      params: {
        'order_id': _id(orderId),
        'extra_fee_piasters': extraFeeInPiasters,
      },
    ),
  );

  @override
  Future<void> reject(String orderId) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_reject_order',
      params: {'order_id': _id(orderId)},
    ),
  );

  /// One step at a time (rider_mark_step, migration 0018): the order, the
  /// chat and the customer's notification change together. A database
  /// without it only knows "on the way" and "delivered", so the steps fold
  /// onto those two.
  @override
  Future<void> markStep(String orderId, RiderStep step, {Uint8List? photo}) =>
      supabaseGuard(() async {
        try {
          final String? photoUrl = photo == null
              ? null
              : await _uploadPickupPhoto(orderId, photo);
          await _client.rpc<void>(
            'rider_mark_step',
            params: {
              'order_id': _id(orderId),
              'step': step.wire,
              'photo_url': ?photoUrl,
            },
          );
          return;
        } on PostgrestException catch (error) {
          // PGRST202: the function is not on this database yet.
          if (error.code != 'PGRST202') rethrow;
        }
        await _client.rpc<void>(
          'rider_update_order',
          params: {
            'order_id': _id(orderId),
            'new_status': switch (step) {
              RiderStep.arrived || RiderStep.delivered => 'delivered',
              _ => 'onTheWay',
            },
          },
        );
      });

  @override
  Future<void> shareLocation(double latitude, double longitude) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'rider_update_location',
          params: {'lat': latitude, 'lng': longitude},
        ),
      );

  @override
  Future<RiderStats> getStats() => supabaseGuard(() async {
    final List<dynamic> rows;
    try {
      rows = await _client.rpc<List<dynamic>>('rider_stats');
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return const RiderStats();
    }
    if (rows.isEmpty) return const RiderStats();
    final Map<dynamic, dynamic> row = rows.first as Map<dynamic, dynamic>;
    return RiderStats(
      averageRating: double.tryParse('${row['average_rating'] ?? 0}') ?? 0,
      ratings: int.tryParse('${row['ratings'] ?? 0}') ?? 0,
      delivered: int.tryParse('${row['delivered'] ?? 0}') ?? 0,
      deliveredToday: int.tryParse('${row['delivered_today'] ?? 0}') ?? 0,
    );
  });

  /// The photo goes under the order's folder, which is what lets the
  /// rider carrying it upload there (migration 0023).
  Future<String> _uploadPickupPhoto(String orderId, Uint8List photo) async {
    final String path = '$orderId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage
        .from('pickup-photos')
        .uploadBinary(
          path,
          photo,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return _client.storage.from('pickup-photos').getPublicUrl(path);
  }

  /// rider_is_online (migration 0032). Before it, every rider was online.
  @override
  Future<bool> isOnline() => supabaseGuard(() async {
    try {
      return await _client.rpc<Object?>('rider_is_online') == true;
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return true;
    }
  });

  @override
  Future<bool> setOnline(bool online) => supabaseGuard(
    () async =>
        await _client.rpc<Object?>(
          'rider_set_online',
          params: {'online': online},
        ) ==
        true,
  );

  @override
  Future<void> offerPrice(String orderId, int extraInPiasters) => supabaseGuard(
    () => _client.rpc<Object?>(
      'rider_offer_price',
      params: {'order_id': _id(orderId), 'extra_piasters': extraInPiasters},
    ),
  );

  @override
  Future<void> withdrawPrice(String orderId) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_withdraw_price',
      params: {'order_id': _id(orderId)},
    ),
  );

  @override
  Future<void> rateCustomer(String orderId, int stars) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_rate_customer',
      params: {'order_id': _id(orderId), 'stars': stars},
    ),
  );

  @override
  Future<void> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  ) => supabaseGuard(() async {
    final String receiptUrl = await _uploadPickupPhoto(orderId, receipt);
    await _client.rpc<void>(
      'rider_set_purchase',
      params: {
        'order_id': _id(orderId),
        'amount_piasters': amountInPiasters,
        'receipt_url': receiptUrl,
      },
    );
  });

  @override
  Future<List<RiderRating>> getRatings() => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>(
      'rider_ratings',
    );
    return [
      for (final Object? row in rows)
        if (row is Map)
          RiderRating(
            received: row['direction'] == 'received',
            orderId: '${row['order_id']}',
            stars: _int(row['stars']),
            otherName: '${row['other_name'] ?? ''}',
            ratedAt:
                DateTime.tryParse('${row['rated_at']}')?.toLocal() ??
                DateTime.fromMillisecondsSinceEpoch(0),
          ),
    ];
  });

  /// rider_wallet (migration 0021); an older database has no wallet yet.
  @override
  Future<RiderWallet> getWallet() => supabaseGuard(() async {
    final List<dynamic> rows;
    try {
      rows = await _client.rpc<List<dynamic>>('rider_wallet');
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return const RiderWallet();
    }
    if (rows.isEmpty) return const RiderWallet();
    final Map<dynamic, dynamic> row = rows.first as Map<dynamic, dynamic>;
    return RiderWallet(
      todayCollectedInPiasters: _int(row['today_collected']),
      todayTransfersInPiasters: _int(row['today_transfers']),
      todayEarningsInPiasters: _int(row['today_earnings']),
      todayOrders: _int(row['today_orders']),
      balanceDueInPiasters: _int(row['balance_due']),
      settledInPiasters: _int(row['settled_total']),
      // The wallet (migration 0033); an older database has none, so 0.
      balanceInPiasters: _int(row['balance']),
      minBalanceInPiasters: row['min_balance'] == null
          ? -10000
          : _int(row['min_balance']),
      blocked: row['blocked'] == true,
      withdrawalDays: row['withdrawal_days'] == null
          ? 7
          : _int(row['withdrawal_days']),
      pendingWithdrawalInPiasters: _int(row['pending_withdrawal']),
      nextWithdrawalAt: DateTime.tryParse('${row['next_withdrawal_at'] ?? ''}')
          ?.toLocal(),
    );
  });

  @override
  Future<List<LedgerEntry>> getLedger() => supabaseGuard(() async {
    final String? me = _client.auth.currentUser?.id;
    final List<dynamic> rows;
    try {
      rows = await _client
          .from('rider_ledger')
          .select()
          .eq('rider_id', me ?? '')
          .order('created_at', ascending: false)
          .limit(100);
    } on PostgrestException catch (error) {
      // 42P01 / PGRST205: no ledger table on this database yet.
      if (error.code != '42P01' && error.code != 'PGRST205') rethrow;
      return const [];
    }
    return [
      for (final Object? item in rows)
        if (item is Map)
          LedgerEntry(
            id: '${item['id']}',
            kind: LedgerKind.parse(item['kind']),
            method: '${item['method'] ?? 'cash'}',
            amountInPiasters: _int(item['amount_piasters']),
            createdAt:
                DateTime.tryParse('${item['created_at']}')?.toLocal() ??
                DateTime.fromMillisecondsSinceEpoch(0),
            orderId: item['order_id'] == null ? null : '${item['order_id']}',
            reference: '${item['reference'] ?? ''}',
            status: PaymentRecordStatus.parse(item['status']),
            walletInPiasters: _int(item['wallet_piasters']),
            note: '${item['note'] ?? ''}',
          ),
    ];
  });

  /// rider_wallet_stats (migration 0042); an older database has none yet,
  /// so the dashboard shows an empty period.
  @override
  Future<RiderWalletStats> getWalletStats(StatsPeriod period) =>
      supabaseGuard(() async {
        try {
          final Object? json = await _client.rpc<Object?>(
            'rider_wallet_stats',
            params: {'days': period.days},
          );
          return RiderWalletStatsModel.fromJson(json, period);
        } on PostgrestException catch (error) {
          if (error.code != 'PGRST202' && error.code != '42883') rethrow;
          return RiderWalletStats(period: period);
        }
      });

  /// rider_request_withdrawal and rider_cancel_withdrawal (migration 0033).
  @override
  Future<void> requestWithdrawal(int amountInPiasters) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_request_withdrawal',
      params: {'amount_piasters': amountInPiasters},
    ),
  );

  @override
  Future<void> cancelWithdrawal() =>
      supabaseGuard(() => _client.rpc<void>('rider_cancel_withdrawal'));
}
