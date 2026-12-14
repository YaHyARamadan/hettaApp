import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_chat_line_tile.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_icon_line.dart';
import 'package:material_ui/material_ui.dart';

/// The whole conversation between the customer and the rider, oldest first.
class OrderChatSection extends StatelessWidget {
  const OrderChatSection({super.key, required this.chat});

  final List<OrderChatLine> chat;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return OrderFileSection(
      icon: AppIcons.chat,
      title: l10n.adminOrderChat(chat.length),
      child: chat.isEmpty
          ? OrderIconLine(
              icon: AppIcons.chat,
              text: l10n.adminOrderNoChat,
              muted: true,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final OrderChatLine line in chat)
                  OrderChatLineTile(line: line),
              ],
            ),
    );
  }
}
