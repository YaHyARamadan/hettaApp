import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/payment/domain/usecases/confirm_payment_usecase.dart';
import 'package:hetta/features/payment/domain/usecases/get_payment_methods_usecase.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';

/// ViewModel for the payment screen: loads the methods, tracks the selected
/// one and confirms the order.
final class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit(this._getPaymentMethods, this._confirmPayment)
    : super(const PaymentLoading());

  final GetPaymentMethodsUseCase _getPaymentMethods;
  final ConfirmPaymentUseCase _confirmPayment;

  Future<void> load() async {
    emit(const PaymentLoading());
    final result = await _getPaymentMethods();
    if (isClosed) return;
    result.fold(
      (failure) => emit(PaymentLoadError(failure)),
      (methods) => emit(
        PaymentReady(
          methods: methods,
          selectedMethodId: methods.isEmpty ? null : methods.first.id,
        ),
      ),
    );
  }

  void select(String methodId) {
    if (state case final PaymentReady ready when !ready.isSubmitting) {
      emit(ready.copyWith(selectedMethodId: methodId));
    }
  }

  Future<void> confirm() async {
    final PaymentState current = state;
    if (current is! PaymentReady || current.isSubmitting) return;
    final String? methodId = current.selectedMethodId;
    if (methodId == null) return;

    emit(current.copyWith(isSubmitting: true));
    final result = await _confirmPayment(methodId: methodId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(current.copyWith(submitFailure: failure)),
      (orderId) => emit(current.copyWith(confirmedOrderId: orderId)),
    );
  }
}
