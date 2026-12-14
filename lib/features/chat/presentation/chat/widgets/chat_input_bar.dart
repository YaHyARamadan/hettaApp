import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_state.dart';
import 'package:material_ui/material_ui.dart';

/// The message field and the send button.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({super.key});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty) return;
    if (await context.read<ChatCubit>().send(_text.text)) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 4,
                maxLength: 1000,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: l10n.chatHint,
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.surfaceCream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            BlocSelector<ChatCubit, ChatState, bool>(
              selector: (state) => state.isSending,
              builder: (context, sending) => IconButton.filled(
                tooltip: l10n.chatSend,
                style: IconButton.styleFrom(
                  // Yellow on black, or black on yellow in the dark look.
                  backgroundColor: AppColors.action,
                  foregroundColor: AppColors.actionIcon,
                ),
                onPressed: sending ? null : _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
