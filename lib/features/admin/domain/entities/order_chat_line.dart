import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';

/// Who wrote a chat line, as the admin reads the conversation.
enum ChatSide {
  customer,
  rider,

  /// Hetta's staff, or a rider who no longer carries the order.
  staff;

  static ChatSide parse(Object? value) =>
      ChatSide.values.asNameMap()['$value'] ?? ChatSide.staff;
}

/// One line of an order's chat for the admin: typed text, a step the
/// rider marked, a price question, a payment or the pickup photo.
final class OrderChatLine extends Equatable {
  const OrderChatLine({
    required this.id,
    required this.side,
    required this.senderName,
    required this.body,
    required this.sentAt,
    this.step,
    this.price,
    this.payment,
    this.photoUrl,
  });

  final String id;
  final ChatSide side;
  final String senderName;
  final String body;
  final DateTime sentAt;
  final RiderStep? step;
  final PriceChange? price;
  final PaymentRecord? payment;
  final String? photoUrl;

  @override
  List<Object?> get props => [
    id,
    side,
    senderName,
    body,
    sentAt,
    step,
    price,
    payment,
    photoUrl,
  ];
}
