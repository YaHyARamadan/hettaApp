import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/clear_history_button.dart';
import 'package:hetta/core/widgets/app_page_header.dart';
import 'package:material_ui/material_ui.dart';

/// The orders tab's top line: the mark and title, clear history and cart.
class OrdersHeader extends StatelessWidget {
  const OrdersHeader({super.key, this.onClear});

  /// Shown as a trash button when there is history to clear.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => AppPageHeader(
    title: AppLocalizations.of(context).ordersTitle,
    actions: [
      if (onClear != null) ClearHistoryButton(onConfirmed: onClear!),
      const CartIconButton(),
    ],
  );
}
