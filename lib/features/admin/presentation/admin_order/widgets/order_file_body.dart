import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_chat_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_contents_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_money_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_people_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_summary_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_timeline_section.dart';
import 'package:material_ui/material_ui.dart';

/// The order's sections, top to bottom: where it stands, the people, what
/// was asked, the money, the chat and the timeline.
class OrderFileBody extends StatelessWidget {
  const OrderFileBody({super.key, required this.file});

  final OrderFile file;

  @override
  Widget build(BuildContext context) {
    final List<ActivityEntry>? timeline = file.timeline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderSummarySection(file: file),
        OrderPeopleSection(file: file),
        OrderContentsSection(file: file),
        OrderMoneySection(file: file),
        OrderChatSection(chat: file.chat),
        if (timeline != null && timeline.isNotEmpty)
          OrderTimelineSection(timeline: timeline),
      ],
    );
  }
}
