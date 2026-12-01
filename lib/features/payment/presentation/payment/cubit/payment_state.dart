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

/// The methods are on screen. [confirmedOrderId] is set once the order is
/// placed, and [submitFailure] when confirming failed.
final class PaymentReady extends PaymentState {
  const PaymentReady({
    required this.methods,
    required this.selectedMethodId,
    this.isSubmitting = false,
    this.confirmedOrderId,
    this.submitFailure,
  });

  final List<PaymentMethod> methods;
  final String? selectedMethodId;
  final bool isSubmitting;
  final String? confirmedOrderId;
  final Failure? submitFailure;

  PaymentReady copyWith({
    String? selectedMethodId,
    bool? isSubmitting,
    String? confirmedOrderId,
    Failure? submitFailure,
  }) => PaymentReady(
    methods: methods,
    selectedMethodId: selectedMethodId ?? this.selectedMethodId,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    confirmedOrderId: confirmedOrderId,
    submitFailure: submitFailure,
  );

  @override
  List<Object?> get props => [
    methods,
    selectedMethodId,
    isSubmitting,
    confirmedOrderId,
    submitFailure,
  ];
}
