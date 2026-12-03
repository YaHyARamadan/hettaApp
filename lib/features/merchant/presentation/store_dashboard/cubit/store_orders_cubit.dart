import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/domain/usecases/merchant_usecases.dart';

/// The store's orders, re-read every 15 seconds so new ones show up.
final class StoreOrdersCubit extends LoadCubit<List<StoreOrder>> {
  StoreOrdersCubit(this._get, this._answer, this.storeId) {
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => load(silent: true),
    );
  }

  final GetStoreOrdersUseCase _get;
  final AnswerStoreOrderUseCase _answer;
  final String storeId;
  late final Timer _timer;

  @override
  Future<Either<Failure, List<StoreOrder>>> request() => _get(storeId);

  Future<Failure?> answer(String orderId, {required bool accept}) async {
    final result = await _answer(orderId, accept: accept);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
