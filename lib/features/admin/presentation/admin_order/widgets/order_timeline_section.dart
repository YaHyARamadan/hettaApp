import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/activity_tile.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:material_ui/material_ui.dart';

/// Every change to the order with its time and who made it.
class OrderTimelineSection extends StatelessWidget {
  const OrderTimelineSection({super.key, required this.timeline});

  final List<ActivityEntry> timeline;

  @override
  Widget build(BuildContext context) => OrderFileSection(
    icon: AppIcons.history,
    title: AppLocalizations.of(context).adminOrderTimeline,
    child: Column(
      children: [
        for (final ActivityEntry entry in timeline)
          ActivityTile(entry: entry, showOrder: false),
      ],
    ),
  );
}
