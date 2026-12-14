import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/chat/domain/usecases/chat_usecases.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_state.dart';

/// ViewModel for one order's chat: listens to the live message stream and
/// sends new messages.
final class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._watch, this._send, [this._answer]) : super(const ChatState());

  final WatchChatUseCase _watch;
  final SendChatMessageUseCase _send;
  final AnswerChatCardUseCase? _answer;
  StreamSubscription<dynamic>? _subscription;
  String _orderId = '';

  void open(String orderId) {
    _orderId = orderId;
    _subscription?.cancel();
    _subscription = _watch(orderId).listen(
      (result) => result.fold(
        (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
        (messages) =>
            emit(state.copyWith(isLoading: false, messages: messages)),
      ),
    );
  }

  /// Returns true when the message was sent, so the field can be cleared.
  Future<bool> send(String body) async {
    if (state.isSending) return false;
    emit(state.copyWith(isSending: true));
    final result = await _send(_orderId, body);
    if (isClosed) return false;
    emit(
      state.copyWith(isSending: false, failure: result.getLeft().toNullable()),
    );
    return result.isRight();
  }

  /// The customer's answer to a price card. The card updates itself from
  /// the live stream.
  Future<Failure?> answerPrice(String changeId, {required bool accept}) async {
    final AnswerChatCardUseCase? answer = _answer;
    if (answer == null) return null;
    return (await answer.price(
      changeId,
      accept: accept,
    )).getLeft().toNullable();
  }

  /// The customer confirms a payment, or says it was not them.
  Future<Failure?> answerPayment(String entryId, {required bool mine}) async {
    final AnswerChatCardUseCase? answer = _answer;
    if (answer == null) return null;
    return (await answer.payment(entryId, mine: mine)).getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
