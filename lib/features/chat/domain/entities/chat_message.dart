import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';

final class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.body,
    required this.sentAt,
    required this.isMine,
    this.step,
    this.price,
    this.payment,
    this.photoUrl,
  });

  final String id;
  final String body;
  final DateTime sentAt;

  /// Sent by the signed-in user.
  final bool isMine;

  /// Set when the row is a step the rider marked (at the restaurant, picked
  /// up...), not something someone typed.
  final RiderStep? step;

  /// Set when the rider asked for a new total: the card the customer answers.
  final PriceChange? price;

  /// Set when the rider recorded money for the order.
  final PaymentRecord? payment;

  /// Set when the row is the photo the rider took at pickup.
  final String? photoUrl;

  @override
  List<Object?> get props => [
    id,
    body,
    sentAt,
    isMine,
    step,
    price,
    payment,
    photoUrl,
  ];
}
