import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_state.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_input_bar.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/message_bubble.dart';
import 'package:material_ui/material_ui.dart';

/// Messages, newest at the bottom, and the input bar.
class ChatView extends StatelessWidget {
  const ChatView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: Column(
          children: [
            AppBackHeader(title: l10n.chatTitle(orderId)),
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
                    itemBuilder: (context, index) => MessageBubble(
                      message:
                          state.messages[state.messages.length - 1 - index],
                    ),
                  );
                },
              ),
            ),
            const ChatInputBar(),
          ],
        ),
      ),
    );
  }
}
