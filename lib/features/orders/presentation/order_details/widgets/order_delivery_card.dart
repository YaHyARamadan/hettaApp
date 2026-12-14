import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_info_row.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// Where the order goes and how it is paid.
class OrderDeliveryCard extends StatelessWidget {
  const OrderDeliveryCard({super.key, required this.details});

  final OrderDetails details;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      child: Column(
        children: [
          if (details.addressText.isNotEmpty) ...[
            OrderInfoRow(
              icon: AppIcons.location,
              label: l10n.checkoutDeliveryAddress,
              value: details.addressText,
            ),
            const SizedBox(height: 16),
          ],
          OrderInfoRow(
            icon: PaymentMethodText.icon(details.paymentMethod),
            label: l10n.checkoutPaymentMethod,
            value: PaymentMethodText.name(l10n, details.paymentMethod),
          ),
        ],
      ),
    );
  }
}
