import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';

sealed class OrderDetailsState extends Equatable {
  const OrderDetailsState();

  @override
  List<Object?> get props => [];
}

final class OrderDetailsLoading extends OrderDetailsState {
  const OrderDetailsLoading();
}

final class OrderDetailsError extends OrderDetailsState {
  const OrderDetailsError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// The order on screen. [reorderLines] is set when a reorder is ready to be
/// added to the cart; [actionFailure] when rating or reordering failed.
final class OrderDetailsLoaded extends OrderDetailsState {
  const OrderDetailsLoaded(
    this.details, {
    this.isBusy = false,
    this.reorderLines,
    this.actionFailure,
  });

  final OrderDetails details;
  final bool isBusy;
  final List<ReorderLine>? reorderLines;
  final Failure? actionFailure;

  @override
  List<Object?> get props => [
    details,
    isBusy,
    reorderLines?.map((l) => (l.product, l.quantity)).toList(),
    actionFailure,
  ];
}
