import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:material_ui/material_ui.dart';

/// The leading icon of a payment row: a soft circle for a method, or the
/// solid yellow circle for an action such as "Add new card".
class PaymentMethodIcon extends StatelessWidget {
  const PaymentMethodIcon({super.key, required PaymentMethodType this.type})
    : icon = null;

  const PaymentMethodIcon.action({super.key, required IconData this.icon})
    : type = null;

  final PaymentMethodType? type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final IconData? actionIcon = icon;
    if (actionIcon != null) {
      return AppIconCircle(icon: actionIcon, size: 40);
    }
    return AppIconCircle(
      icon: switch (type!) {
        PaymentMethodType.cash => AppIcons.cash,
        PaymentMethodType.card => AppIcons.card,
        PaymentMethodType.wallet => AppIcons.wallet,
        PaymentMethodType.instapay => AppIcons.instapay,
        PaymentMethodType.vodafoneCash => AppIcons.vodafoneCash,
      },
      size: 40,
      backgroundColor: AppColors.surfaceCream,
    );
  }
}
