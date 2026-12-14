import 'package:hetta/shared/domain/entities/order_status.dart';

/// Where the rider is with an order they took, step by step. The rider marks
/// each one; the customer's timeline and the order chat follow.
enum RiderStep {
  accepted('accepted'),
  atStore('at_store'),
  pickedUp('picked_up'),
  arrived('arrived'),
  delivered('delivered');

  const RiderStep(this.wire);

  /// The value stored on the order and in the chat.
  final String wire;

  /// The step the rider marks after this one, or null at the end.
  RiderStep? get next =>
      index + 1 < RiderStep.values.length ? RiderStep.values[index + 1] : null;

  static RiderStep? parse(Object? value) {
    for (final RiderStep step in RiderStep.values) {
      if (step.wire == '$value') return step;
    }
    return null;
  }

  /// The step an order is on: the stored one, or (on an older database that
  /// does not store steps) the closest one its status allows.
  static RiderStep resolve(Object? stored, OrderStatus status) =>
      parse(stored) ??
      switch (status) {
        OrderStatus.onTheWay => RiderStep.pickedUp,
        OrderStatus.delivered => RiderStep.delivered,
        _ => RiderStep.accepted,
      };
}
