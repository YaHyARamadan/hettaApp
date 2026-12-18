import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/payment/data/payment_service.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/data/requests_service.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';

final class MyRequestsCubit extends LoadCubit<List<CustomRequest>> {
  MyRequestsCubit();

  final RequestsService _service = RequestsService();
  final PaymentService _payment = PaymentService();

  @override
  Future<List<CustomRequest>> request() => _service.mine();

  Future<List<RequestOffer>> offers(String requestId) async {
    try {
      return await _service.offers(requestId);
    } catch (_) {
      return const [];
    }
  }

  Future<PaymentMethod?> paymentMethod(String methodId) async {
    try {
      final List<PaymentMethod> methods = await _payment.getPaymentMethods();
      return methods.where((m) => m.id == methodId).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  Future<({String? orderId, Failure? failure})> accept(
    CustomRequest request,
    String offerId, {
    String? paymentReference,
  }) => _accepting ??= _acceptOnce(
    request,
    offerId,
    paymentReference,
  ).whenComplete(() => _accepting = null);

  Future<({String? orderId, Failure? failure})>? _accepting;

  Future<({String? orderId, Failure? failure})> _acceptOnce(
    CustomRequest request,
    String offerId,
    String? paymentReference,
  ) async {
    try {
      final String orderId = await _service.accept(
        offerId,
        needsReference: request.paysByTransfer,
        paymentReference: paymentReference,
      );
      if (!isClosed) await load(silent: true);
      return (orderId: orderId, failure: null);
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return (orderId: null, failure: toFailure(error));
    }
  }

  Future<Failure?> cancel(String requestId) async {
    try {
      await _service.cancel(requestId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
