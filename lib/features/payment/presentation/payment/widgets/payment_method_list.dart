import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_method_icon.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_method_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The selectable payment methods, followed by the "Add new card" row
/// when [onAddCard] is given.
class PaymentMethodList extends StatelessWidget {
  const PaymentMethodList({
    super.key,
    required this.methods,
    required this.selectedMethodId,
    required this.onSelect,
    this.onAddCard,
  });

  final List<PaymentMethod> methods;
  final String? selectedMethodId;
  final ValueChanged<String> onSelect;
  final VoidCallback? onAddCard;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final PaymentMethod method in methods) ...[
          PaymentMethodTile(
            leading: PaymentMethodIcon(type: method.type),
            title: _title(l10n, method.type),
            subtitle: _subtitle(l10n, method.type),
            selected: method.id == selectedMethodId,
            onTap: () => onSelect(method.id),
          ),
          const SizedBox(height: 8),
        ],
        if (onAddCard case final VoidCallback addCard)
          PaymentMethodTile(
            leading: const PaymentMethodIcon.action(icon: AppIcons.add),
            title: l10n.paymentAddCardTitle,
            subtitle: l10n.paymentAddCardSubtitle,
            onTap: addCard,
          ),
      ],
    );
  }

  static String _title(AppLocalizations l10n, PaymentMethodType type) =>
      switch (type) {
        PaymentMethodType.cash => l10n.paymentCashTitle,
        PaymentMethodType.card => l10n.paymentCardTitle,
        PaymentMethodType.wallet => l10n.paymentWalletTitle,
        PaymentMethodType.instapay => l10n.paymentInstapayTitle,
        PaymentMethodType.vodafoneCash => l10n.paymentVodafoneTitle,
      };

  static String _subtitle(AppLocalizations l10n, PaymentMethodType type) =>
      switch (type) {
        PaymentMethodType.cash => l10n.paymentCashSubtitle,
        PaymentMethodType.card => l10n.paymentCardSubtitle,
        PaymentMethodType.wallet => l10n.paymentWalletSubtitle,
        PaymentMethodType.instapay => l10n.paymentInstapaySubtitle,
        PaymentMethodType.vodafoneCash => l10n.paymentVodafoneSubtitle,
      };
}
