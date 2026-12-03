import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';

final class MyRequestsCubit extends LoadCubit<List<CustomRequest>> {
  MyRequestsCubit(this._mine, this._offers, this._accept, this._cancel);

  final GetMyRequestsUseCase _mine;
  final GetOffersUseCase _offers;
  final AcceptOfferUseCase _accept;
  final CancelRequestUseCase _cancel;

  @override
  Future<Either<Failure, List<CustomRequest>>> request() => _mine();

  Future<Either<Failure, List<RequestOffer>>> offers(String requestId) =>
      _offers(requestId);

  /// Returns the new order id on success.
  Future<Either<Failure, String>> accept(String offerId) async {
    final result = await _accept(offerId);
    if (!isClosed) await load(silent: true);
    return result;
  }

  Future<Failure?> cancel(String requestId) async {
    final result = await _cancel(requestId);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
