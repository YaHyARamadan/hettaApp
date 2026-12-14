import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/shared/data/models/payment_record_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';

void main() {
  test('a price card body keeps a reason that contains a bar', () {
    final PriceChange? price = PriceChangeModel.fromChatBody(
      '7|10000|12500|accepted|meat went up | 2 kg',
    );
    expect(price, isNotNull);
    expect(price!.id, '7');
    expect(price.oldTotalInPiasters, 10000);
    expect(price.newTotalInPiasters, 12500);
    expect(price.differenceInPiasters, 2500);
    expect(price.status, PriceChangeStatus.accepted);
    expect(price.reason, 'meat went up | 2 kg');
  });

  test('a broken price body is not a card', () {
    expect(PriceChangeModel.fromChatBody('hello'), isNull);
  });

  test('a payment card body reads method, amount, reference and status', () {
    final PaymentRecord? payment = PaymentRecordModel.fromChatBody(
      '12|vodafone_cash|25000|01012345678|pending',
    );
    expect(payment, isNotNull);
    expect(payment!.isTransfer, isTrue);
    expect(payment.amountInPiasters, 25000);
    expect(payment.reference, '01012345678');
    expect(payment.status, PaymentRecordStatus.pending);
  });

  test('a cash payment has no reference', () {
    final PaymentRecord? payment = PaymentRecordModel.fromChatBody(
      '3|cash|9000||confirmed',
    );
    expect(payment!.reference, isEmpty);
    expect(payment.isTransfer, isFalse);
  });
}
