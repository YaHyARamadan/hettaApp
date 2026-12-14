import 'package:flutter/services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/home/domain/entities/home_voucher.dart';
import 'package:material_ui/material_ui.dart';

/// A coupon like a ticket: what it takes off, the code and when it ends.
/// Tapping it copies the code for the cart.
class HomeVoucherCard extends StatelessWidget {
  const HomeVoucherCard({super.key, required this.voucher});

  final HomeVoucher voucher;

  static const double width = 220;
  static const double height = 64;

  Future<void> _copy(BuildContext context) async {
    final String copied = AppLocalizations.of(context).voucherCopied;
    await Clipboard.setData(ClipboardData(text: voucher.code));
    if (context.mounted) AppSnackBar.success(context, copied);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? until = voucher.expiresAt;
    final String what = voucher.onDelivery
        ? l10n.voucherOnDelivery('${voucher.percentOff}')
        : l10n.voucherOnOrder('${voucher.percentOff}');
    return SizedBox(
      width: width,
      height: height,
      child: AppPressable(
        child: Semantics(
          button: true,
          label: '$what. ${l10n.voucherCopy(voucher.code)}',
          excludeSemantics: true,
          child: Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.cardAll,
              side: BorderSide(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _copy(context),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    color: AppColors.primary,
                    alignment: Alignment.center,
                    child: const Icon(
                      AppIcons.offer,
                      color: AppColors.onPrimary,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            what,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  voucher.code,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.ltr,
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                AppIcons.copy,
                                size: 14,
                                color: AppColors.ink500,
                              ),
                              if (until != null) ...[
                                const Spacer(),
                                Text(
                                  l10n.voucherUntil(
                                    '${until.day}/${until.month}',
                                  ),
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.ink700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
