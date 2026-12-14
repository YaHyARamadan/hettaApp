import 'package:hetta/shared/domain/entities/payment_record.dart';

/// Reads the body of a 'payment' chat message:
/// `<id>|<method>|<amount>|<reference>|<status>`.
abstract final class PaymentRecordModel {
  static PaymentRecord? fromChatBody(String body) {
    final List<String> parts = body.split('|');
    if (parts.length < 5) return null;
    return PaymentRecord(
      id: parts[0],
      method: parts[1],
      amountInPiasters: int.tryParse(parts[2]) ?? 0,
      reference: parts.sublist(3, parts.length - 1).join('|'),
      status: PaymentRecordStatus.parse(parts.last),
    );
  }
}
