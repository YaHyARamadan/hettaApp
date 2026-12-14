import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_orders_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_kpi_tile.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Today at a glance, from the live order list: orders, in progress,
/// delivered and sales.
class AdminKpiStrip extends StatelessWidget {
  const AdminKpiStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<AdminOrdersCubit, LoadState<List<StaffOrder>>>(
      builder: (context, state) {
        final List<StaffOrder> all = switch (state) {
          Loaded<List<StaffOrder>>(:final data) => data,
          _ => const [],
        };
        final DateTime now = DateTime.now();
        final List<StaffOrder> today = [
          for (final StaffOrder order in all)
            if (DateUtils.isSameDay(order.createdAt, now)) order,
        ];
        final int active = all.where((o) => o.status.isActive).length;
        final List<StaffOrder> delivered = [
          for (final StaffOrder order in today)
            if (order.status == OrderStatus.delivered) order,
        ];
        final int sales = delivered.fold(
          0,
          (sum, o) => sum + o.totalInPiasters,
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              AdminKpiTile(
                icon: AppIcons.receipt,
                label: l10n.adminKpiToday,
                value: today.length,
              ),
              AdminKpiTile(
                icon: AppIcons.delivery,
                label: l10n.adminKpiActive,
                value: active,
              ),
              AdminKpiTile(
                icon: AppIcons.successCheck,
                label: l10n.adminKpiDelivered,
                value: delivered.length,
              ),
              AdminKpiTile(
                icon: AppIcons.cash,
                label: l10n.adminKpiSales,
                value: sales,
                format: (v) => Formatters.formatPiasters(v, lang),
              ),
            ],
          ),
        );
      },
    );
  }
}
