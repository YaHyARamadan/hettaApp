import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/support/presentation/support/cubit/support_cubit.dart';
import 'package:hetta/features/support/presentation/support/widgets/support_view.dart';
import 'package:material_ui/material_ui.dart';

/// "Help & Support": call, WhatsApp or e-mail the shop.
abstract final class SupportSheet {
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) => BlocProvider<SupportCubit>(
      create: (_) => getIt<SupportCubit>()..load(),
      child: const SupportView(),
    ),
  );
}
