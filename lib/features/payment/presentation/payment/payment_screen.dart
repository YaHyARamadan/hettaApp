import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/confirm_payment_bar.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_method_list.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_security_note.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_skeleton.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = 'assets/images/auth/otp_mascot.png';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, this.cubit});

  /// Injected in tests; the app resolves the cubit from get_it.
  final PaymentCubit? cubit;

  @override
  Widget build(BuildContext context) => BlocProvider<PaymentCubit>(
    create: (_) => (cubit ?? getIt<PaymentCubit>())..load(),
    child: const _PaymentView(),
  );
}

class _PaymentView extends StatelessWidget {
  const _PaymentView();

  void _onStateChanged(BuildContext context, PaymentState state) {
    if (state is! PaymentReady) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.confirmedOrderId case final String orderId) {
      HapticFeedback.mediumImpact();
      context.goNamed(
        RouteNames.orderTracking,
        pathParameters: {'orderId': orderId},
      );
    } else if (state.submitFailure case final failure?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    }
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).comingSoon)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<PaymentCubit, PaymentState>(
      listenWhen: (PaymentState previous, PaymentState current) =>
          current is PaymentReady &&
          (current.confirmedOrderId != null || current.submitFailure != null),
      listener: _onStateChanged,
      builder: (BuildContext context, PaymentState state) => Scaffold(
        backgroundColor: Colors.transparent,
        body: AppGradientBackground(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    AppBackHeader(title: l10n.paymentTitle),
                    AppHeroBanner(
                      title: l10n.paymentHeroTitle,
                      subtitle: l10n.paymentHeroSubtitle,
                      imageAsset: _heroAsset,
                    ),
                    const SizedBox(height: 16),
                    switch (state) {
                      PaymentLoading() => const PaymentSkeleton(),
                      PaymentLoadError(:final failure) => AppErrorView(
                        message: failureMessage(l10n, failure),
                        retryLabel: l10n.homeRetry,
                        onRetry: () => context.read<PaymentCubit>().load(),
                      ),
                      PaymentReady(:final methods) when methods.isEmpty =>
                        AppEmptyView(
                          icon: AppIcons.card,
                          message: l10n.paymentEmpty,
                        ),
                      PaymentReady(:final methods, :final selectedMethodId) =>
                        PaymentMethodList(
                          methods: methods,
                          selectedMethodId: selectedMethodId,
                          onSelect: context.read<PaymentCubit>().select,
                          onAddCard: () => _showComingSoon(context),
                        ),
                    },
                    if (state is PaymentReady) ...[
                      const SizedBox(height: 16),
                      const PaymentSecurityNote(),
                    ],
                  ],
                ),
              ),
              if (state is PaymentReady && state.methods.isNotEmpty)
                ConfirmPaymentBar(
                  isLoading: state.isSubmitting,
                  onPressed: state.selectedMethodId == null
                      ? null
                      : context.read<PaymentCubit>().confirm,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
