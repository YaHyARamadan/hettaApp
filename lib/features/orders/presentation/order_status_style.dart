import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:material_ui/material_ui.dart';

/// How an order status looks: its icon and color, and its label.
extension OrderStatusStyle on OrderStatus {
  IconData get icon => switch (this) {
    OrderStatus.delivered => AppIcons.check,
    OrderStatus.onTheWay => AppIcons.delivery,
    OrderStatus.preparing => AppIcons.preparing,
    OrderStatus.pending => AppIcons.timer,
    OrderStatus.cancelled => AppIcons.close,
  };

  Color get color => switch (this) {
    OrderStatus.delivered => AppColors.success,
    OrderStatus.onTheWay || OrderStatus.preparing => AppColors.primaryDeep,
    OrderStatus.pending => AppColors.onSurface.withValues(alpha: 0.6),
    OrderStatus.cancelled => AppColors.error,
  };

  String label(AppLocalizations l10n) => switch (this) {
    OrderStatus.delivered => l10n.orderStatusDelivered,
    OrderStatus.onTheWay => l10n.orderStatusOnTheWay,
    OrderStatus.preparing => l10n.trackingStepPreparing,
    OrderStatus.pending => l10n.orderStatusPending,
    OrderStatus.cancelled => l10n.orderStatusCancelled,
  };
}
