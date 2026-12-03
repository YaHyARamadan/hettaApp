import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/my_requests_view.dart';
import 'package:material_ui/material_ui.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<MyRequestsCubit>()..load(),
    child: const MyRequestsView(),
  );
}
