import 'package:hetta/features/home/presentation/home/widgets/home_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.homeCubit});

  final HomeCubit? homeCubit;

  @override
  Widget build(BuildContext context) => homeCubit == null
      ? BlocProvider<HomeCubit>(
          create: (BuildContext context) => getIt<HomeCubit>(),
          child: const HomeView(),
        )
      : BlocProvider<HomeCubit>.value(
          value: homeCubit!,
          child: const HomeView(),
        );
}
