import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_cubit.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_apply_view.dart';
import 'package:material_ui/material_ui.dart';

/// "Register as a partner": a customer applies to deliver with Hetta and
/// follows the answer here.
class CourierApplyScreen extends StatelessWidget {
  const CourierApplyScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CourierApplyCubit>()..start(),
    child: const CourierApplyView(),
  );
}
