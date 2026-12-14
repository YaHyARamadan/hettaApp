import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_state.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_input_bar.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_message_tile.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_read_only_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Messages, newest at the bottom, and the input bar.
class ChatView extends StatelessWidget {
  const ChatView({
    super.key,
    required this.orderId,
    this.readOnly = false,
    this.title,
    this.header,
    this.footer,
  });

  final String orderId;

  /// An admin reviewing the chat: no input bar and no answers.
  final bool readOnly;

  /// Replaces "Chat #id" in the header.
  final String? title;

  /// Pinned under the header, above the messages.
  final Widget? header;

  /// Pinned above the input bar.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: Column(
          children: [
            AppBackHeader(title: title ?? l10n.chatTitle(orderId)),
            ?header,
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.messages.isEmpty) {
                    return AppEmptyView(
                      icon: Icons.chat_bubble_outline_rounded,
                      message: l10n.chatEmpty,
                    );
                  }
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final ChatMessage message =
                          state.messages[state.messages.length - 1 - index];
                      return ChatMessageTile(
                        message: message,
                        readOnly: readOnly,
                      );
                    },
                  );
                },
              ),
            ),
            ?footer,
            if (readOnly) const ChatReadOnlyBar() else const ChatInputBar(),
          ],
        ),
      ),
    );
  }
}
