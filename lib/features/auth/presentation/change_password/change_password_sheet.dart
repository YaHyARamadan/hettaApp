import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import 'package:hetta/features/auth/presentation/change_password/widgets/change_password_form.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet to set a new password for the signed-in user.
abstract final class ChangePasswordSheet {
  /// Returns true when the password was changed.
  static Future<bool> show(BuildContext context) async {
    final bool? changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => BlocProvider<ChangePasswordCubit>(
        create: (_) => getIt<ChangePasswordCubit>(),
        child: const ChangePasswordForm(),
      ),
    );
    return changed ?? false;
  }
}
