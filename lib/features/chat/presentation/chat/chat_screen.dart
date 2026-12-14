import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_view.dart';
import 'package:material_ui/material_ui.dart';

/// The chat of one order. Other pages build on it: [title] replaces the
/// header's title, [header] sits under it (the rider's order card) and
/// [footer] above the input bar (the rider's step buttons).
class ChatScreen extends StatelessWidget {
  const ChatScreen({
    super.key,
    required this.orderId,
    this.readOnly = false,
    this.title,
    this.header,
    this.footer,
  });

  final String orderId;
  final bool readOnly;
  final String? title;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ChatCubit>()..open(orderId),
    child: ChatView(
      orderId: orderId,
      readOnly: readOnly,
      title: title,
      header: header,
      footer: footer,
    ),
  );
}
