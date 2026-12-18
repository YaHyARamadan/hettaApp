import 'dart:async';

import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/merchant/data/merchant_service.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';

/// The store's orders, re-read every 15 seconds so new ones show up.
final class StoreOrdersCubit extends LoadCubit<List<StoreOrder>> {
  StoreOrdersCubit(this.storeId) {
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => load(silent: true),
    );
  }

  final MerchantService _service = MerchantService();
  final String storeId;
  late final Timer _timer;

  @override
  Future<List<StoreOrder>> request() => _service.orders(storeId);

  Future<Failure?> answer(String orderId, {required bool accept}) async {
    try {
      await _service.answer(orderId, accept: accept);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
