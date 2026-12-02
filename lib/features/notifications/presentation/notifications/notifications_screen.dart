import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/notifications/cubit/notifications_cubit.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notification_list.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notifications_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<NotificationsCubit>(
      create: (_) => getIt<NotificationsCubit>(param1: lang)..load(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final NotificationsCubit cubit = context.read<NotificationsCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppBackHeader(title: l10n.profileNotifications),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => cubit.load(silent: true),
                child:
                    BlocBuilder<
                      NotificationsCubit,
                      LoadState<List<AppNotification>>
                    >(
                      builder: (context, state) => ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          AppLoadStateView<List<AppNotification>>(
                            state: state,
                            loading: const NotificationsSkeleton(),
                            onRetry: cubit.load,
                            isEmpty: (items) => items.isEmpty,
                            empty: AppEmptyView(
                              icon: AppIcons.notification,
                              message: l10n.notificationsEmpty,
                            ),
                            builder: (items) =>
                                NotificationList(notifications: items),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
