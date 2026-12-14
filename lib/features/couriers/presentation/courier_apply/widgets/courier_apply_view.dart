import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_cubit.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_state.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_apply_form.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_apply_skeleton.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_intro.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_status_card.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The application page, step by step: what the work is, the form, then
/// "under review" until the admin answers. The main action sits at the
/// bottom.
class CourierApplyView extends StatefulWidget {
  const CourierApplyView({super.key});

  @override
  State<CourierApplyView> createState() => _CourierApplyViewState();
}

class _CourierApplyViewState extends State<CourierApplyView> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _age = TextEditingController();

  @override
  void dispose() {
    for (final TextEditingController c in [
      _name,
      _phone,
      _address,
      _city,
      _age,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Opens the form filled in from the profile, or from the last
  /// application after a rejection.
  void _startForm() {
    final CourierApplyCubit cubit = context.read<CourierApplyCubit>();
    final CourierApplyState state = cubit.state;
    final CourierApplication? last = state.application;
    void fill(TextEditingController field, String? text) {
      if (field.text.isEmpty && text != null) field.text = text;
    }

    fill(_name, last?.fullName ?? state.knownName);
    fill(_phone, last?.phone ?? state.knownPhone);
    fill(_address, last?.address);
    fill(_city, last?.city);
    fill(_age, last == null ? null : '${last.age}');
    cubit.startForm();
  }

  Future<void> _addPaper(CourierPaper paper, XFile picked) async {
    final CourierApplyCubit cubit = context.read<CourierApplyCubit>();
    final String extension = picked.name.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpg';
    await cubit.addPaper(
      paper,
      await picked.readAsBytes(),
      extension: extension,
    );
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final String sent = AppLocalizations.of(context).courierSent;
    final bool done = await context.read<CourierApplyCubit>().send(
      fullName: _name.text,
      phone: _phone.text,
      address: _address.text,
      city: _city.text,
      age: _age.text,
    );
    if (done && mounted) AppSnackBar.success(context, sent);
  }

  /// The account is read again as a rider; the router then moves to the
  /// rider's pages (and if it could not be read, the rider page opens all
  /// the same: the server already counts the account as a rider).
  Future<void> _becomeRider() async {
    await context.read<CourierApplyCubit>().becomeRider();
    if (mounted) context.goNamed(RouteNames.rider);
  }

  void _onFailure(BuildContext context, CourierApplyState state) {
    final Failure? failure = state.failure;
    if (failure == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CourierFormProblem? problem = CourierFormProblem.of(failure);
    AppSnackBar.error(
      context,
      problem == null
          ? failureMessage(l10n, failure)
          : CourierText.problem(l10n, problem),
    );
  }

  Widget? _action(AppLocalizations l10n, CourierApplyState state) =>
      switch (state.step) {
        CourierApplyStep.intro => AppButton(
          label: state.application == null
              ? l10n.courierStart
              : l10n.courierApplyAgain,
          trailingIcon: AppIcons.arrowForward,
          onPressed: _startForm,
        ),
        CourierApplyStep.form => AppButton(
          label: l10n.courierSend,
          isLoading: state.isSending,
          onPressed: state.uploading == null ? _send : null,
        ),
        CourierApplyStep.approved => AppButton(
          label: l10n.courierOpenRider,
          trailingIcon: AppIcons.arrowForward,
          onPressed: _becomeRider,
        ),
        _ => null,
      };

  Widget _body(CourierApplyState state) {
    final CourierApplyCubit cubit = context.read<CourierApplyCubit>();
    final CourierApplication? application = state.application;
    return switch (state.step) {
      CourierApplyStep.loading => const CourierApplySkeleton(),
      CourierApplyStep.failed => AppErrorView(
        failure: state.loadFailure,
        onRetry: cubit.start,
      ),
      CourierApplyStep.intro => CourierIntro(
        rejectedFor: application?.rejectReason,
      ),
      CourierApplyStep.form => CourierApplyForm(
        state: state,
        name: _name,
        phone: _phone,
        address: _address,
        city: _city,
        age: _age,
        onVehicle: cubit.setVehicle,
        onStudent: cubit.setStudent,
        onPaper: _addPaper,
      ),
      CourierApplyStep.pending ||
      CourierApplyStep.approved => CourierStatusCard(application: application!),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<CourierApplyCubit, CourierApplyState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: _onFailure,
      builder: (context, state) {
        final Widget? action = _action(l10n, state);
        return Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: action == null
              ? null
              : AppBottomActionBar(child: action),
          body: AppGradientBackground(
            child: RefreshIndicator(
              onRefresh: context.read<CourierApplyCubit>().start,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  AppBackHeader(title: l10n.courierTitle),
                  _body(state),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
