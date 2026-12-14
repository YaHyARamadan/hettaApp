import 'package:hetta/features/home/domain/entities/home_voucher.dart';

/// A row of the `home_vouchers()` function.
final class HomeVoucherModel {
  const HomeVoucherModel({
    required this.code,
    required this.percentOff,
    this.kind = 'order',
    this.expiresAt,
  });

  final String code;
  final int percentOff;
  final String kind;
  final DateTime? expiresAt;

  factory HomeVoucherModel.fromJson(Map<String, dynamic> json) =>
      HomeVoucherModel(
        code: '${json['code'] ?? ''}',
        percentOff: (json['percent_off'] as num?)?.toInt() ?? 0,
        kind: '${json['kind'] ?? 'order'}',
        expiresAt: DateTime.tryParse('${json['expires_at']}')?.toLocal(),
      );

  HomeVoucher toEntity() => HomeVoucher(
    code: code,
    percentOff: percentOff,
    onDelivery: kind == 'delivery',
    expiresAt: expiresAt,
  );
}
