import 'dart:typed_data';

import 'package:hetta/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';

/// A rider's board without a server: two orders to take, one waiting on
/// the rider's price, one on the way, a private order at the shop waiting
/// for its bill, and one delivered.
final class RiderFakeDataSource implements RiderRemoteDataSource {
  RiderFakeDataSource() : _orders = _sample();

  final Map<String, StaffOrder> _orders;
  bool _online = true;

  static Map<String, StaffOrder> _sample() {
    final DateTime now = DateTime.now();
    StaffOrder order(
      String id, {
      OrderStatus status = OrderStatus.pending,
      bool mine = false,
      OrderKind kind = OrderKind.restaurant,
      String store = '',
      String customer = 'Mona Adel',
      double? rating,
      int ratings = 0,
      RiderStep step = RiderStep.accepted,
      ExtraFeeStatus fee = ExtraFeeStatus.none,
      String request = '',
      bool private = false,
    }) => StaffOrder(
      id: id,
      status: status,
      createdAt: now.subtract(const Duration(minutes: 12)),
      totalInPiasters: 18500,
      paymentMethod: 'cash',
      addressText: '14 Fouad St, Alexandria',
      customerName: customer,
      customerPhone: '+201000000000',
      itemCount: 2,
      latitude: 31.2001,
      longitude: 29.9187,
      hasRider: mine,
      assignedToMe: mine,
      pickupLatitude: 31.2089,
      pickupLongitude: 29.9092,
      pickupLabel: store,
      extraFeeInPiasters: fee == ExtraFeeStatus.proposed ? 1000 : 0,
      extraFeeStatus: fee,
      riderStep: step,
      items: const [
        StaffOrderItem(name: 'Koshary', quantity: 2, unitInPiasters: 6500),
        StaffOrderItem(name: 'Rice pudding', quantity: 1, unitInPiasters: 3000),
      ],
      distanceKm: 2.4,
      riderNetInPiasters: 2500,
      storeName: store,
      storeNameEn: store,
      kind: kind,
      requestText: request,
      isPrivate: private,
      customerRating: rating,
      customerRatings: ratings,
      priceExpiresAt: fee == ExtraFeeStatus.proposed
          ? now.add(const Duration(minutes: 7))
          : null,
    );

    return {
      '101': order('101', store: 'Koshary Eltahrir', rating: 4.6, ratings: 12),
      '102': order(
        '102',
        kind: OrderKind.parcel,
        customer: 'Karim',
        request: 'Pick up the keys from the doorman',
      ),
      '103': order(
        '103',
        mine: true,
        kind: OrderKind.market,
        store: 'Fresh Market',
        fee: ExtraFeeStatus.proposed,
      ),
      '104': order(
        '104',
        status: OrderStatus.preparing,
        mine: true,
        store: 'Koshary Eltahrir',
        step: RiderStep.atStore,
        rating: 5,
        ratings: 3,
      ),
      '106': order(
        '106',
        status: OrderStatus.preparing,
        mine: true,
        kind: OrderKind.market,
        store: 'Seoudi Market',
        step: RiderStep.atStore,
        request: '2 kg tomatoes, 1 kg cucumbers and a pack of Juhayna milk',
        private: true,
      ),
      '107': order(
        '107',
        kind: OrderKind.market,
        store: 'Pharmacy',
        request: 'Panadol Extra and a pack of tissues',
        private: true,
      ),
      '105': order(
        '105',
        status: OrderStatus.delivered,
        mine: true,
        kind: OrderKind.market,
        store: 'Fresh Market',
        step: RiderStep.delivered,
      ),
    };
  }

  @override
  Future<List<StaffOrder>> getOrders() async => _orders.values.toList();

  @override
  Future<void> claim(String orderId, int extraFeeInPiasters) async {}

  @override
  Future<void> reject(String orderId) async => _orders.remove(orderId);

  @override
  Future<void> markStep(
    String orderId,
    RiderStep step, {
    Uint8List? photo,
  }) async {}

  @override
  Future<void> shareLocation(double latitude, double longitude) async {}

  @override
  Future<RiderStats> getStats() async => const RiderStats(
    averageRating: 4.8,
    ratings: 20,
    delivered: 140,
    deliveredToday: 6,
  );

  @override
  Future<bool> isOnline() async => _online;

  @override
  Future<bool> setOnline(bool online) async => _online = online;

  @override
  Future<void> offerPrice(String orderId, int extraInPiasters) async {}

  @override
  Future<void> withdrawPrice(String orderId) async {}

  @override
  Future<void> rateCustomer(String orderId, int stars) async {}

  @override
  Future<void> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  ) async {}

  @override
  Future<List<RiderRating>> getRatings() async => [
    RiderRating(
      received: true,
      orderId: '98',
      stars: 5,
      otherName: 'Mona Adel',
      ratedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    RiderRating(
      received: false,
      orderId: '97',
      stars: 4,
      otherName: 'Karim',
      ratedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  /// A withdrawal waiting for the admin, or 0.
  int pendingWithdrawal = 0;

  @override
  Future<RiderWallet> getWallet() async => RiderWallet(
    todayCollectedInPiasters: 54000,
    todayEarningsInPiasters: 15000,
    todayOrders: 6,
    balanceDueInPiasters: 4500,
    balanceInPiasters: 12500,
    pendingWithdrawalInPiasters: pendingWithdrawal,
  );

  @override
  Future<List<LedgerEntry>> getLedger() async => [
    LedgerEntry(
      id: '3',
      kind: LedgerKind.earning,
      method: 'instapay',
      amountInPiasters: 2400,
      walletInPiasters: 2400,
      orderId: '104',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    LedgerEntry(
      id: '2',
      kind: LedgerKind.earning,
      method: 'cash',
      amountInPiasters: 1600,
      walletInPiasters: -400,
      orderId: '103',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    LedgerEntry(
      id: '1',
      kind: LedgerKind.withdrawal,
      method: 'cash',
      amountInPiasters: 5000,
      walletInPiasters: -5000,
      note: 'InstaPay',
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  /// A busy fortnight and quieter weeks before it, by day.
  @override
  Future<RiderWalletStats> getWalletStats(StatsPeriod period) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    const List<int> pattern = [6, 0, 4, 9, 7, 3, 11, 5, 8, 2, 10, 6, 4, 7];
    final List<EarningsBar> days = [
      for (int i = period.days - 1; i >= 0; i--)
        EarningsBar(
          start: today.subtract(Duration(days: i)),
          orders: pattern[i % pattern.length],
          earningsInPiasters: pattern[i % pattern.length] * 2150,
        ),
    ];
    final int orders = days.fold(0, (sum, d) => sum + d.orders);
    final int earnings = days.fold(0, (sum, d) => sum + d.earningsInPiasters);
    return RiderWalletStats(
      period: period,
      earningsInPiasters: earnings,
      orders: orders,
      commissionInPiasters: (earnings * 0.18).round(),
      collectedInPiasters: earnings * 6,
      transfersInPiasters: earnings,
      withdrawnInPiasters: period.days > 7 ? 50000 : 0,
      walletInInPiasters: (earnings * 0.4).round(),
      walletOutInPiasters: (earnings * 0.18).round(),
      previousEarningsInPiasters: (earnings * 0.86).round(),
      previousOrders: (orders * 0.9).round(),
      lifetimeEarningsInPiasters: earnings * 5,
      lifetimeOrders: orders * 5,
      days: days,
    );
  }

  @override
  Future<void> requestWithdrawal(int amountInPiasters) async =>
      pendingWithdrawal = amountInPiasters;

  @override
  Future<void> cancelWithdrawal() async => pendingWithdrawal = 0;
}
