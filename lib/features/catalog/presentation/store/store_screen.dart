import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/catalog/presentation/store/cubit/store_cubit.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_view.dart';
import 'package:material_ui/material_ui.dart';

/// A restaurant's page, by its id.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context) {
    // Read here, not in `create`: a provider's create may not depend on
    // inherited widgets.
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (_) =>
          getIt<StoreCubit>(param1: storeId, param2: languageCode)..load(),
      child: const StoreView(),
    );
  }
}
