import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_cubit.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_state.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/order_problem_form.dart';
import 'package:material_ui/material_ui.dart';

/// The problem page; it owns the text the customer is writing.
class OrderProblemView extends StatefulWidget {
  const OrderProblemView({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderProblemView> createState() => _OrderProblemViewState();
}

class _OrderProblemViewState extends State<OrderProblemView> {
  final TextEditingController _story = TextEditingController();

  @override
  void dispose() {
    _story.dispose();
    super.dispose();
  }

  /// Sent: the thread opens in its place. Failed: say why.
  void _onChanged(BuildContext context, OrderProblemState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.reportId case final String id?) {
      AppSnackBar.success(context, l10n.reportSent);
      context.pushReplacementNamed(
        RouteNames.reportThread,
        pathParameters: {'reportId': id},
      );
    } else if (state.failure case final Failure failure?) {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.problemTooShort
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<OrderProblemCubit, OrderProblemState>(
      listenWhen: (previous, current) =>
          current.reportId != previous.reportId ||
          (current.failure != null && current.failure != previous.failure),
      listener: _onChanged,
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: AppBottomActionBar(
          child: AppButton(
            label: l10n.problemSend,
            isLoading: state.isSending,
            onPressed: () => context.read<OrderProblemCubit>().send(
              orderId: widget.orderId,
              body: _story.text,
            ),
          ),
        ),
        body: AppGradientBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppBackHeader(title: l10n.problemTitle),
              ),
              Expanded(
                child: OrderProblemForm(
                  orderId: widget.orderId,
                  story: _story,
                  photo: state.photo,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
