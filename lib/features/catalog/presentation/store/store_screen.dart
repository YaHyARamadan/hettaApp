import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/catalog/presentation/store/cubit/store_cubit.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_view.dart';
import 'package:material_ui/material_ui.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => getIt<StoreCubit>(
      param1: storeId,
      param2: Localizations.localeOf(context).languageCode,
    )..load(),
    child: const StoreView(),
  );
}
