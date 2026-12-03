import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_view.dart';
import 'package:material_ui/material_ui.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ChatCubit>()..open(orderId),
    child: ChatView(orderId: orderId),
  );
}
