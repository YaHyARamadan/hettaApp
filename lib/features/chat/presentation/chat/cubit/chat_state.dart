import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/chat/domain/entities/chat_message.dart';

final class ChatState extends Equatable {
  const ChatState({
    this.messages = const [],
    this.isLoading = true,
    this.isSending = false,
    this.failure,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isSending;
  final Failure? failure;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isSending,
    Failure? failure,
  }) => ChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    failure: failure,
  );

  @override
  List<Object?> get props => [messages, isLoading, isSending, failure];
}
