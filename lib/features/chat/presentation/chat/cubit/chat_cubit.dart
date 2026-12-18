import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/chat/data/chat_service.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_state.dart';

/// ViewModel for one order's chat: listens to the live message stream and
/// sends new messages.
final class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(const ChatState());

  final ChatService _service = ChatService();
  StreamSubscription<List<ChatMessage>>? _subscription;
  String _orderId = '';

  void open(String orderId) {
    _orderId = orderId;
    _subscription?.cancel();
    _subscription = _service.watch(orderId).listen(
      (messages) => emit(state.copyWith(isLoading: false, messages: messages)),
      onError: (Object error) =>
          emit(state.copyWith(isLoading: false, failure: toFailure(error))),
    );
  }

  Future<bool> send(String body) async {
    final String text = body.trim();
    if (text.isEmpty || state.isSending) return false;
    emit(state.copyWith(isSending: true));
    try {
      await _service.send(_orderId, text);
      if (isClosed) return false;
      emit(state.copyWith(isSending: false));
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(isSending: false, failure: toFailure(error)));
      return false;
    }
  }

  Future<Failure?> answerPrice(String changeId, {required bool accept}) async {
    try {
      await _service.answerPrice(changeId, accept: accept);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> answerPayment(String entryId, {required bool mine}) async {
    try {
      await _service.answerPayment(entryId, mine: mine);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
