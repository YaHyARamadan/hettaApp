import 'package:equatable/equatable.dart';

final class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.body,
    required this.sentAt,
    required this.isMine,
  });

  final String id;
  final String body;
  final DateTime sentAt;

  /// Sent by the signed-in user.
  final bool isMine;

  @override
  List<Object?> get props => [id, body, sentAt, isMine];
}
