import 'dart:typed_data';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException;

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

class RiderService {
  static const int minRaise = 100;
  static const int maxRaise = 100000;
  static const List<int> raiseChoices = [500, 1000, 1500, 2000];
  static const int minPurchaseAmount = 100;
  static const int maxPurchaseAmount = 10000000;

  static int _id(String orderId) => int.tryParse(orderId) ?? -1;

  Future<List<StaffOrder>> getOrders() => supabaseGuard(() async {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      'staff_orders',
    );
    return [
      for (final row in rows)
        StaffOrderModel.fromJson(
          Map<String, dynamic>.from(row as Map),
          myId: me,
        ),
    ];
  });

  Future<void> claim(String orderId, {int extraFeeInPiasters = 0}) =>
      supabaseGuard(
        () => AppServices.supabase.rpc<void>(
          'rider_claim_order',
          params: {
            'order_id': _id(orderId),
            'extra_fee_piasters': extraFeeInPiasters,
          },
        ),
      );

  Future<void> reject(String orderId) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'rider_reject_order',
      params: {'order_id': _id(orderId)},
    ),
  );

  Future<void> markStep(StaffOrder order, {Uint8List? photo}) async {
    final RiderStep? next = order.riderStep.next;
    if (next == null || !order.assignedToMe) {
      throw const ValidationFailure('No next step.');
    }
    if (next == RiderStep.pickedUp && order.needsPurchase) {
      throw const ValidationFailure('purchase');
    }
    final bool needsPhoto =
        next == RiderStep.pickedUp || next == RiderStep.delivered;
    if (needsPhoto && (photo == null || photo.isEmpty)) {
      throw const ValidationFailure('photo');
    }
    await supabaseGuard(() async {
      try {
        final String? photoUrl = photo == null
            ? null
            : await _uploadPickupPhoto(order.id, photo);
        await AppServices.supabase.rpc<void>(
          'rider_mark_step',
          params: {
            'order_id': _id(order.id),
            'step': next.wire,
            'photo_url': ?photoUrl,
          },
        );
        return;
      } on PostgrestException catch (error) {
        if (error.code != 'PGRST202') rethrow;
      }
      await AppServices.supabase.rpc<void>(
        'rider_update_order',
        params: {
          'order_id': _id(order.id),
          'new_status': switch (next) {
            RiderStep.arrived || RiderStep.delivered => 'delivered',
            _ => 'onTheWay',
          },
        },
      );
    });
  }

  Future<void> shareLocation(GeoPoint point) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'rider_update_location',
      params: {'lat': point.latitude, 'lng': point.longitude},
    ),
  );

  Future<RiderStats> getStats() => supabaseGuard(() async {
    final List<dynamic> rows;
    try {
      rows = await AppServices.supabase.rpc<List<dynamic>>('rider_stats');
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

  Future<String> _uploadPickupPhoto(String orderId, Uint8List photo) async {
    final String path = '$orderId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await AppServices.supabase.storage
        .from('pickup-photos')
        .uploadBinary(
          path,
          photo,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return AppServices.supabase.storage
        .from('pickup-photos')
        .getPublicUrl(path);
  }

  Future<bool> isOnline() => supabaseGuard(() async {
    try {
      return await AppServices.supabase.rpc<Object?>('rider_is_online') == true;
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return true;
    }
  });

  Future<bool> setOnline(bool online) => supabaseGuard(
    () async =>
        await AppServices.supabase.rpc<Object?>(
          'rider_set_online',
          params: {'online': online},
        ) ==
        true,
  );

  Future<void> offerPrice(StaffOrder order, int extraInPiasters) async {
    if (order.hasRider) throw const ValidationFailure('Already taken.');
    if (extraInPiasters < minRaise || extraInPiasters > maxRaise) {
      throw const ValidationFailure('raise');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<Object?>(
        'rider_offer_price',
        params: {
          'order_id': _id(order.id),
          'extra_piasters': extraInPiasters,
        },
      ),
    );
  }

  Future<void> withdrawPrice(StaffOrder order) async {
    if (!order.isMyPendingOffer) {
      throw const ValidationFailure('No open price.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'rider_withdraw_price',
        params: {'order_id': _id(order.id)},
      ),
    );
  }

  Future<void> rateCustomer(StaffOrder order, int stars) async {
    if (stars < 1 || stars > 5) throw const ValidationFailure('rating');
    if (!order.isMine || order.status != OrderStatus.delivered) {
      throw const ValidationFailure('Not delivered.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'rider_rate_customer',
        params: {'order_id': _id(order.id), 'stars': stars},
      ),
    );
  }

  Future<void> setPurchase(
    StaffOrder order,
    int amountInPiasters,
    Uint8List? receipt,
  ) async {
    if (!order.needsPurchase) throw const ValidationFailure('No purchase.');
    if (amountInPiasters < minPurchaseAmount ||
        amountInPiasters > maxPurchaseAmount) {
      throw const ValidationFailure('purchase amount');
    }
    if (receipt == null || receipt.isEmpty) {
      throw const ValidationFailure('photo');
    }
    await supabaseGuard(() async {
      final String receiptUrl = await _uploadPickupPhoto(order.id, receipt);
      await AppServices.supabase.rpc<void>(
        'rider_set_purchase',
        params: {
          'order_id': _id(order.id),
          'amount_piasters': amountInPiasters,
          'receipt_url': receiptUrl,
        },
      );
    });
  }

  Future<List<RiderRating>> getRatings() => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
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

  Future<RiderWallet> getWallet() => supabaseGuard(() async {
    final List<dynamic> rows;
    try {
      rows = await AppServices.supabase.rpc<List<dynamic>>('rider_wallet');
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

  Future<List<LedgerEntry>> getLedger() => supabaseGuard(() async {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    final List<dynamic> rows;
    try {
      rows = await AppServices.supabase
          .from('rider_ledger')
          .select()
          .eq('rider_id', me ?? '')
          .order('created_at', ascending: false)
          .limit(100);
    } on PostgrestException catch (error) {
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

  Future<RiderWalletStats> getWalletStats(StatsPeriod period) =>
      supabaseGuard(() async {
        try {
          final Object? json = await AppServices.supabase.rpc<Object?>(
            'rider_wallet_stats',
            params: {'days': period.days},
          );
          return RiderWalletStats.fromJson(json, period);
        } on PostgrestException catch (error) {
          if (error.code != 'PGRST202' && error.code != '42883') rethrow;
          return RiderWalletStats(period: period);
        }
      });

  Future<void> requestWithdrawal(
    RiderWallet wallet,
    int amountInPiasters, {
    DateTime? now,
  }) async {
    if (!wallet.canWithdraw(now ?? DateTime.now())) {
      throw const ValidationFailure('withdraw');
    }
    if (amountInPiasters < RiderWallet.minWithdrawalInPiasters ||
        amountInPiasters > wallet.balanceInPiasters) {
      throw const ValidationFailure('amount');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'rider_request_withdrawal',
        params: {'amount_piasters': amountInPiasters},
      ),
    );
  }

  Future<void> cancelWithdrawal() => supabaseGuard(
    () => AppServices.supabase.rpc<void>('rider_cancel_withdrawal'),
  );
}
