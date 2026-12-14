import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_icon_line.dart';
import 'package:hetta/shared/presentation/widgets/order_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Where the order stands, when it was placed, and its trip: from the
/// store (or the pickup point) to the customer's door.
class OrderSummarySection extends StatelessWidget {
  const OrderSummarySection({super.key, required this.file});

  final OrderFile file;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final String store = arabic ? file.storeNameAr : file.storeNameEn;
    final String from = store.isNotEmpty ? store : file.pickupLabel;
    final double? km = file.distanceKm;
    return OrderFileSection(
      icon: AppIcons.receipt,
      title: l10n.adminOrderSummary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OrderStatusChip(status: file.status),
          ),
          const SizedBox(height: 8),
          OrderIconLine(
            icon: AppIcons.timer,
            text: l10n.adminOrderPlacedAt(
              Formatters.formatDateTime(file.createdAt),
            ),
          ),
          if (file.deliveredAt case final DateTime at)
            OrderIconLine(
              icon: AppIcons.check,
              text: l10n.adminOrderDeliveredAt(Formatters.formatDateTime(at)),
            ),
          if (from.isNotEmpty)
            OrderIconLine(
              icon: AppIcons.storefront,
              text: l10n.staffBuyFrom(from),
            ),
          if (file.addressText.isNotEmpty)
            OrderIconLine(icon: AppIcons.location, text: file.addressText),
          if (km != null)
            OrderIconLine(
              icon: AppIcons.map,
              text: l10n.adminOrderDistance(km.toStringAsFixed(1)),
              muted: true,
            ),
        ],
      ),
    );
  }
}
