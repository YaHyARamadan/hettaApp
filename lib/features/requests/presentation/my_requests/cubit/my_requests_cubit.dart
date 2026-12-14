import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';

final class MyRequestsCubit extends LoadCubit<List<CustomRequest>> {
  MyRequestsCubit(
    this._mine,
    this._offers,
    this._accept,
    this._cancel,
    this._methods,
  );

  final GetMyRequestsUseCase _mine;
  final GetOffersUseCase _offers;
  final AcceptOfferUseCase _accept;
  final CancelRequestUseCase _cancel;
  final GetPaymentMethodsUseCase _methods;

  @override
  Future<Either<Failure, List<CustomRequest>>> request() => _mine();

  Future<Either<Failure, List<RequestOffer>>> offers(String requestId) =>
      _offers(requestId);

  /// The method a request is paid with, for a transfer's account number.
  Future<PaymentMethod?> paymentMethod(String methodId) async =>
      (await _methods())
          .toNullable()
          ?.where((m) => m.id == methodId)
          .firstOrNull;

  /// Returns the new order id on success. A request paid by transfer
  /// sends the transfer's [paymentReference] with it.
  /// A second tap while one is in flight gets the same answer instead of
  /// sending a second request.
  Future<Either<Failure, String>> accept(
    CustomRequest request,
    String offerId, {
    String? paymentReference,
  }) => _accepting ??= _acceptOnce(
    request,
    offerId,
    paymentReference,
  ).whenComplete(() => _accepting = null);

  Future<Either<Failure, String>>? _accepting;

  Future<Either<Failure, String>> _acceptOnce(
    CustomRequest request,
    String offerId,
    String? paymentReference,
  ) async {
    final result = await _accept(
      offerId,
      needsReference: request.paysByTransfer,
      paymentReference: paymentReference,
    );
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
