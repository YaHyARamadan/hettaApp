import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/reports/presentation/reports/cubit/reports_cubit.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/reports_view.dart';
import 'package:material_ui/material_ui.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ReportsCubit>()..load(),
    child: const ReportsView(),
  );
}
