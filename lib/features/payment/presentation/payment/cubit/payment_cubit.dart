import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/data/payment_service.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';

/// ViewModel for the payment methods screen: shows the methods and saves the
/// chosen one as the default that checkout preselects.
final class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit() : super(const PaymentLoading());

  final PaymentService _service = PaymentService();

  Future<void> load() async {
    emit(const PaymentLoading());
    try {
      final List<PaymentMethod> methods = await _service.getPaymentMethods();
      if (isClosed) return;
      final String? preferred = _service.preferredMethodId();
      final bool preferredExists = methods.any((m) => m.id == preferred);
      emit(
        PaymentReady(
          methods: methods,
          selectedMethodId: preferredExists
              ? preferred
              : methods.firstOrNull?.id,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(PaymentLoadError(toFailure(error)));
    }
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
    await _service.setPreferredMethod(methodId);
    if (isClosed) return;
    emit(current.copyWith(saved: true));
  }
}
