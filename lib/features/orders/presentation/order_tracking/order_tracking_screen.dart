import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/order_tracking_content.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId, this.cubit});

  final String orderId;

  /// Injected in tests; the app resolves the cubit from get_it.
  final OrderTrackingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<OrderTrackingCubit>(
      create: (_) =>
          (cubit ?? getIt<OrderTrackingCubit>())
            ..load(orderId: orderId, languageCode: languageCode),
      child: _OrderTrackingView(orderId: orderId),
    );
  }
}

class _OrderTrackingView extends StatelessWidget {
  const _OrderTrackingView({required this.orderId});

  final String orderId;

  Future<void> _reload(BuildContext context, {bool silent = false}) =>
      context.read<OrderTrackingCubit>().load(
        orderId: orderId,
        languageCode: Localizations.localeOf(context).languageCode,
        silent: silent,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppBackHeader(title: l10n.trackingTitle),
            ),
            Expanded(
              child: BlocBuilder<OrderTrackingCubit, OrderTrackingState>(
                builder: (BuildContext context, OrderTrackingState state) =>
                    switch (state) {
                      OrderTrackingLoading() => const TrackingSkeleton(),
                      OrderTrackingError(:final failure) => AppErrorView(
                        message: failureMessage(l10n, failure),
                        retryLabel: l10n.homeRetry,
                        onRetry: () => _reload(context),
                      ),
                      OrderTrackingLoaded(:final tracking) => RefreshIndicator(
                        color: AppColors.onSurface,
                        backgroundColor: AppColors.surfaceCream,
                        onRefresh: () => _reload(context, silent: true),
                        child: OrderTrackingContent(tracking: tracking),
                      ),
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
