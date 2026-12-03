import 'package:hetta/features/notifications/presentation/notifications/widgets/notifications_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/notifications/presentation/notifications/cubit/notifications_cubit.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<NotificationsCubit>(
      create: (_) => getIt<NotificationsCubit>(param1: lang)..load(),
      child: const NotificationsView(),
    );
  }
}
