import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_payment_card.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_price_card.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_step_note.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/message_bubble.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_photo_card.dart';
import 'package:material_ui/material_ui.dart';

/// One row of the chat: a rider step, a price card, a payment card or a
/// typed message. Cards the rider sent are answered by the customer only;
/// a reviewing admin ([readOnly]) sees them without buttons.
class ChatMessageTile extends StatelessWidget {
  const ChatMessageTile({
    super.key,
    required this.message,
    this.readOnly = false,
  });

  final ChatMessage message;
  final bool readOnly;

  Future<void> _report(BuildContext context, Future<Failure?> answer) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Failure? failure = await answer;
    if (!context.mounted) return;
    if (failure != null) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canAnswer = !readOnly && !message.isMine;
    final ChatCubit cubit = context.read<ChatCubit>();
    if (message.step case final step?) {
      return ChatStepNote(step: step, sentAt: message.sentAt);
    }
    if (message.price case final price?) {
      return ChatPriceCard(
        price: price,
        sentAt: message.sentAt,
        onAnswer: canAnswer
            ? (accept) =>
                  _report(context, cubit.answerPrice(price.id, accept: accept))
            : null,
      );
    }
    if (message.payment case final payment?) {
      return ChatPaymentCard(
        payment: payment,
        sentAt: message.sentAt,
        onAnswer: canAnswer
            ? (mine) async {
                await _report(
                  context,
                  cubit.answerPayment(payment.id, mine: mine),
                );
                if (!mine && context.mounted) {
                  AppSnackBar.success(
                    context,
                    AppLocalizations.of(context).chatPaymentReported,
                  );
                }
              }
            : null,
      );
    }
    if (message.photoUrl case final url?) {
      return ChatPhotoCard(url: url, sentAt: message.sentAt);
    }
    return MessageBubble(message: message);
  }
}
