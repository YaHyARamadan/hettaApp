import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';

/// ViewModel for the payment methods screen: shows the methods and saves the
/// chosen one as the default that checkout preselects.
final class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit(this._getMethods, this._getPreferred, this._setPreferred)
    : super(const PaymentLoading());

  final GetPaymentMethodsUseCase _getMethods;
  final GetPreferredPaymentMethodUseCase _getPreferred;
  final SetPreferredPaymentMethodUseCase _setPreferred;

  Future<void> load() async {
    emit(const PaymentLoading());
    final result = await _getMethods();
    if (isClosed) return;
    result.fold((failure) => emit(PaymentLoadError(failure)), (methods) {
      final String? preferred = _getPreferred();
      final bool preferredExists = methods.any((m) => m.id == preferred);
      emit(
        PaymentReady(
          methods: methods,
          selectedMethodId: preferredExists
              ? preferred
              : methods.firstOrNull?.id,
        ),
      );
    });
  }

  void select(String methodId) {
    if (state case final PaymentReady ready) {
      emit(ready.copyWith(selectedMethodId: methodId, saved: false));
    }
  }

  Future<void> confirm() async {
    final PaymentState current = state;
    if (current is! PaymentReady) return;
    final String? methodId = current.selectedMethodId;
    if (methodId == null) return;
    await _setPreferred(methodId);
    if (isClosed) return;
    emit(current.copyWith(saved: true));
  }
}
