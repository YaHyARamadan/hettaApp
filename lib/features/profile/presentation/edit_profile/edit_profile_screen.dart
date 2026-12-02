import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_cubit.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_state.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/edit_profile_form.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/edit_profile_skeleton.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/save_changes_bar.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<EditProfileCubit>(
    create: (_) => getIt<EditProfileCubit>()..load(),
    child: const _EditProfileView(),
  );
}

class _EditProfileView extends StatelessWidget {
  const _EditProfileView();

  void _onChanged(BuildContext context, EditProfileState state) {
    if (state is! EditProfileReady) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.saved) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.profileSavedMessage)));
      if (context.canPop()) context.pop();
    } else if (state.saveFailure case final failure?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) =>
          current is EditProfileReady &&
          (current.saved || current.saveFailure != null),
      listener: _onChanged,
      builder: (BuildContext context, EditProfileState state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: state is EditProfileReady
            ? SaveChangesBar(
                isSaving: state.isSaving,
                onPressed: context.read<EditProfileCubit>().save,
              )
            : null,
        body: AppGradientBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppBackHeader(title: l10n.profileEditProfile),
              ),
              Expanded(
                child: switch (state) {
                  EditProfileLoading() => const EditProfileSkeleton(),
                  EditProfileError(:final failure) => AppErrorView(
                    message: failureMessage(l10n, failure),
                    retryLabel: l10n.homeRetry,
                    onRetry: context.read<EditProfileCubit>().load,
                  ),
                  EditProfileReady() => EditProfileForm(state: state),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
