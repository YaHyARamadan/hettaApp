import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

final class PaymentLoading extends PaymentState {
  const PaymentLoading();
}

final class PaymentLoadError extends PaymentState {
  const PaymentLoadError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// The methods are on screen; [saved] turns true once the selection was
/// saved as the user's default.
final class PaymentReady extends PaymentState {
  const PaymentReady({
    required this.methods,
    required this.selectedMethodId,
    this.saved = false,
  });

  final List<PaymentMethod> methods;
  final String? selectedMethodId;
  final bool saved;

  PaymentReady copyWith({String? selectedMethodId, bool? saved}) =>
      PaymentReady(
        methods: methods,
        selectedMethodId: selectedMethodId ?? this.selectedMethodId,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => [methods, selectedMethodId, saved];
}
