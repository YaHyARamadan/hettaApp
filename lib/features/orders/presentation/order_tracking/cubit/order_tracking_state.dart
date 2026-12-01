import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';

sealed class OrderTrackingState extends Equatable {
  const OrderTrackingState();

  @override
  List<Object?> get props => [];
}

final class OrderTrackingLoading extends OrderTrackingState {
  const OrderTrackingLoading();
}

final class OrderTrackingLoaded extends OrderTrackingState {
  const OrderTrackingLoaded(this.tracking);

  final OrderTracking tracking;

  @override
  List<Object?> get props => [tracking];
}

final class OrderTrackingError extends OrderTrackingState {
  const OrderTrackingError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
