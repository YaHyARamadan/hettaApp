import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/presentation/order_status_style.dart';
import 'package:material_ui/material_ui.dart';

/// The status of the order in its color: "Delivered — your order has been
/// delivered!" when it arrived, and the status label otherwise.
class OrderStatusBanner extends StatelessWidget {
  const OrderStatusBanner({
    super.key,
    required this.status,
    required this.createdAt,
  });

  final OrderStatus status;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color color = status.color;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(status.icon, color: AppColors.onSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label(l10n),
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                if (status == OrderStatus.delivered)
                  Text(
                    l10n.orderDetailsDelivered,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            Formatters.formatDateTime(createdAt),
            style: AppTextStyles.caption.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}
